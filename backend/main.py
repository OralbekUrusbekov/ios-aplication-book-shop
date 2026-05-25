from fastapi import FastAPI, Depends, HTTPException, UploadFile, File, status
from fastapi.staticfiles import StaticFiles
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from sqlalchemy.orm import Session
from typing import List, Optional
import os
import shutil
import uuid
import json
import urllib.request
from jose import JWTError, jwt

import crud, models, schemas, auth
from database import SessionLocal, engine, get_db

# Simple .env loader
def load_env():
    env_path = os.path.join(os.path.dirname(__file__), ".env")
    if os.path.exists(env_path):
        with open(env_path, "r") as f:
            for line in f:
                line = line.strip()
                if line and not line.startswith("#"):
                    parts = line.split("=", 1)
                    if len(parts) == 2:
                        key, val = parts[0].strip(), parts[1].strip()
                        os.environ[key] = val

load_env()

# Create upload directories
UPLOAD_DIR = "uploads"
IMAGES_DIR = os.path.join(UPLOAD_DIR, "images")
BOOKS_DIR = os.path.join(UPLOAD_DIR, "files")

os.makedirs(IMAGES_DIR, exist_ok=True)
os.makedirs(BOOKS_DIR, exist_ok=True)

models.Base.metadata.create_all(bind=engine)

app = FastAPI(title="Book Shop API", description="Marketplace API with Ownership Rules")

app.mount("/static", StaticFiles(directory=UPLOAD_DIR), name="static")

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="token", auto_error=False)

# --- Dependencies ---

async def get_current_user(db: Session = Depends(get_db), token: str = Depends(oauth2_scheme)):
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    if token is None:
        raise credentials_exception
    try:
        payload = jwt.decode(token, auth.SECRET_KEY, algorithms=[auth.ALGORITHM])
        username: str = payload.get("sub")
        if username is None:
            raise credentials_exception
        token_data = schemas.TokenData(username=username)
    except JWTError:
        raise credentials_exception
    user = crud.get_user_by_username(db, username=token_data.username)
    if user is None:
        raise credentials_exception
    return user

async def get_current_user_optional(db: Session = Depends(get_db), token: Optional[str] = Depends(oauth2_scheme)):
    if token is None:
        return None
    try:
        payload = jwt.decode(token, auth.SECRET_KEY, algorithms=[auth.ALGORITHM])
        username: str = payload.get("sub")
        if username is None:
            return None
        return crud.get_user_by_username(db, username=username)
    except JWTError:
        return None

# --- Auth Endpoints ---

@app.post("/register", response_model=schemas.User)
def register(user: schemas.UserCreate, db: Session = Depends(get_db)):
    db_user = crud.get_user_by_username(db, username=user.username)
    if db_user:
        raise HTTPException(status_code=400, detail="Username already registered")
    return crud.create_user(db=db, user=user)

@app.post("/token", response_model=schemas.Token)
async def login_for_access_token(form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    user = crud.get_user_by_username(db, username=form_data.username)
    if not user or not auth.verify_password(form_data.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect username or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    access_token = auth.create_access_token(data={"sub": user.username})
    return {"access_token": access_token, "token_type": "bearer"}

@app.get("/users/me", response_model=schemas.User)
async def read_users_me(current_user: models.User = Depends(get_current_user)):
    return current_user

# --- Book Endpoints ---

@app.get("/books/", response_model=List[schemas.Book])
def read_books(skip: int = 0, limit: int = 100, db: Session = Depends(get_db), current_user: Optional[models.User] = Depends(get_current_user_optional)):
    # Now accessible to everyone. is_purchased will be true if logged in and bought.
    user_id = current_user.id if current_user else None
    return crud.get_all_books(db, current_user_id=user_id, skip=skip, limit=limit)

@app.get("/books/{book_id}", response_model=schemas.Book)
def read_book(book_id: str, db: Session = Depends(get_db), current_user: Optional[models.User] = Depends(get_current_user_optional)):
    crud.sync_purchase_counts(db)
    db_book = crud.get_book(db, book_id=book_id)
    if db_book is None:
        raise HTTPException(status_code=404, detail="Book not found")
    
    # Enrichment for single book
    user_id = current_user.id if current_user else None
    is_purchased = db.query(models.UserPurchasedBook).filter_by(user_id=user_id, book_id=book_id).first() is not None if user_id else False
    db_book.is_purchased = is_purchased
    db_book.is_borrowed = is_purchased  # Compatibility
    db_book.borrow_count = db_book.purchase_count  # Compatibility
    return db_book

@app.post("/books/", response_model=schemas.Book)
def create_book(book: schemas.BookCreate, db: Session = Depends(get_db), current_user: models.User = Depends(get_current_user)):
    # If ID is empty or not provided, generate a unique one
    book_id = book.id.strip()
    if not book_id:
        book_id = str(uuid.uuid4())[:8].upper()
    
    db_book = db.query(models.Book).filter(models.Book.id == book_id).first()
    if db_book:
        raise HTTPException(status_code=400, detail="Book ID already registered")
        
    # Update the book object with the generated ID
    book_data = book.dict()
    book_data["id"] = book_id
    
    db_book = models.Book(**book_data, owner_id=current_user.id)
    db.add(db_book)
    db.commit()
    db.refresh(db_book)
    return db_book

@app.put("/books/{book_id}", response_model=schemas.Book)
def update_book(book_id: str, book: schemas.BookUpdate, db: Session = Depends(get_db), current_user: models.User = Depends(get_current_user)):
    db_book = crud.get_book(db, book_id)
    if not db_book:
        raise HTTPException(status_code=404, detail="Book not found")
    
    # Ownership Check for purchase logic is handled in crud.py
    # but we can do a pre-check for better error messages
    if (book.is_purchased is True or book.is_borrowed is True) and db_book.owner_id == current_user.id:
        raise HTTPException(status_code=403, detail="Owners cannot purchase their own books")
    
    updated_book = crud.update_book(db=db, book_id=book_id, book_update=book, current_user_id=current_user.id)
    if updated_book is None:
        raise HTTPException(status_code=403, detail="Unauthorized to update this book")
    return updated_book

@app.delete("/books/{book_id}")
def delete_book(book_id: str, db: Session = Depends(get_db), current_user: models.User = Depends(get_current_user)):
    success = crud.delete_book(db=db, book_id=book_id, owner_id=current_user.id)
    if not success:
        raise HTTPException(status_code=403, detail="Unauthorized or book not found")
    return {"message": "Successfully deleted"}

@app.post("/books/{book_id}/upload-image/")
async def upload_image(book_id: str, file: UploadFile = File(...), db: Session = Depends(get_db), current_user: models.User = Depends(get_current_user)):
    db_book = crud.get_book(db, book_id)
    if not db_book:
        raise HTTPException(status_code=404, detail="Book not found")
    
    if db_book.owner_id != current_user.id:
        raise HTTPException(status_code=403, detail="Only the owner can upload images")
    
    extension = os.path.splitext(file.filename)[1]
    filename = f"{book_id}_{uuid.uuid4().hex[:8]}{extension}"
    file_path = os.path.join(IMAGES_DIR, filename)
    
    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)
    
    db_book.image_url = f"/static/images/{filename}"
    db.commit()
    return {"image_url": db_book.image_url}

# --- Reviews ---

@app.post("/books/{book_id}/reviews/", response_model=schemas.Review)
def add_review(book_id: str, review: schemas.ReviewCreate, db: Session = Depends(get_db)):
    return crud.create_review(db=db, review=review, book_id=book_id)

@app.get("/books/{book_id}/reviews/", response_model=List[schemas.Review])
def get_reviews(book_id: str, db: Session = Depends(get_db)):
    return crud.get_reviews(db=db, book_id=book_id)

@app.get("/stats/", response_model=schemas.LibraryStats)
def read_stats(db: Session = Depends(get_db), current_user: Optional[models.User] = Depends(get_current_user_optional)):
    user_id = current_user.id if current_user else None
    return crud.get_stats(db=db, current_user_id=user_id)

@app.post("/ai/chat")
def ai_chat(chat_req: schemas.AIChatRequest, current_user: models.User = Depends(get_current_user)):
    api_key = os.getenv("OPENROUTER_API_KEY")
    if not api_key:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="OPENROUTER_API_KEY is not configured on the server."
        )
    
    url = "https://openrouter.ai/api/v1/chat/completions"
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
        "HTTP-Referer": "https://github.com/OralbekUrusbekov/ios-aplication-book-shop",
        "X-Title": "BookShop iOS App Backend"
    }
    
    req_messages = [{"role": msg.role, "content": msg.content} for msg in chat_req.messages]
    
    body = {
        "model": chat_req.model,
        "messages": req_messages,
        "temperature": 0.7,
        "max_tokens": 500
    }
    
    try:
        data = json.dumps(body).encode("utf-8")
        req = urllib.request.Request(url, data=data, headers=headers, method="POST")
        with urllib.request.urlopen(req) as response:
            res_data = response.read()
            return json.loads(res_data.decode("utf-8"))
    except urllib.error.HTTPError as http_err:
        try:
            err_body = json.loads(http_err.read().decode("utf-8"))
            err_msg = err_body.get("error", {}).get("message", str(http_err))
        except Exception:
            err_msg = str(http_err)
        raise HTTPException(status_code=http_err.code, detail=f"OpenRouter API error: {err_msg}")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to query OpenRouter: {str(e)}")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
