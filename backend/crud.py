from typing import Optional, List
from sqlalchemy.orm import Session
import models, schemas, auth
from sqlalchemy import func
from datetime import datetime

# --- User Operations ---
def get_user_by_username(db: Session, username: str):
    return db.query(models.User).filter(models.User.username == username).first()

def create_user(db: Session, user: schemas.UserCreate):
    hashed_password = auth.get_password_hash(user.password)
    db_user = models.User(
        username=user.username,
        hashed_password=hashed_password,
        full_name=user.full_name
    )
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    return db_user

# --- Book Operations ---
def get_book(db: Session, book_id: str):
    return db.query(models.Book).filter(models.Book.id == book_id).first()

def sync_purchase_counts(db: Session):
    books = db.query(models.Book).all()
    for book in books:
        actual_count = db.query(models.UserPurchasedBook).filter_by(book_id=book.id).count()
        if book.purchase_count != actual_count:
            book.purchase_count = actual_count
    db.commit()

def get_all_books(db: Session, current_user_id: Optional[int], skip: int = 0, limit: int = 100):
    sync_purchase_counts(db)
    books = db.query(models.Book).offset(skip).limit(limit).all()
    
    # Enrich books with is_purchased_by_me
    for book in books:
        is_purchased = db.query(models.UserPurchasedBook).filter(
            models.UserPurchasedBook.user_id == current_user_id,
            models.UserPurchasedBook.book_id == book.id
        ).first() is not None
        book.is_purchased = is_purchased
        book.is_borrowed = is_purchased  # Compatibility
        book.borrow_count = book.purchase_count  # Compatibility
        
    return books

def create_book(db: Session, book: schemas.BookCreate, owner_id: int):
    book_dict = book.dict()
    db_book = models.Book(**book_dict, owner_id=owner_id)
    db.add(db_book)
    db.commit()
    db.refresh(db_book)
    return db_book

def update_book(db: Session, book_id: str, book_update: schemas.BookUpdate, current_user_id: int):
    db_book = get_book(db, book_id)
    if not db_book: return None
    
    update_data = book_update.dict(exclude_unset=True)
    
    # Special handling for purchase (is_purchased/is_borrowed)
    should_purchase = update_data.pop("is_purchased", None)
    if should_purchase is None:
        should_purchase = update_data.pop("is_borrowed", None)

    basic_info_keys = ["title_kk", "title_ru", "title_en", "author_kk", "author_ru", "author_en", "genre", "page_count", "description_kk", "description_ru", "description_en", "image_url", "file_url"]
    has_basic_update = any(key in update_data for key in basic_info_keys)

    # Only the creator can edit book data. Buyers can only purchase/return.
    if has_basic_update and db_book.owner_id != current_user_id:
        return None
        
    if should_purchase is not None:
        if should_purchase:
            if db_book.owner_id == current_user_id:
                return None
            # Purchase logic
            existing = db.query(models.UserPurchasedBook).filter_by(user_id=current_user_id, book_id=book_id).first()
            if not existing:
                new_purchase = models.UserPurchasedBook(user_id=current_user_id, book_id=book_id)
                db.add(new_purchase)
                db_book.purchase_count += 1
        else:
            # Refund/Cancel logic
            deleted_count = db.query(models.UserPurchasedBook).filter_by(user_id=current_user_id, book_id=book_id).delete()
            if deleted_count and db_book.purchase_count > 0:
                db_book.purchase_count -= deleted_count
            
    for key, value in update_data.items():
        setattr(db_book, key, value)
            
    db.commit()
    sync_purchase_counts(db)
    db.refresh(db_book)
    
    # Re-calculate is_purchased for the response
    is_purchased = db.query(models.UserPurchasedBook).filter_by(user_id=current_user_id, book_id=book_id).first() is not None
    db_book.is_purchased = is_purchased
    db_book.is_borrowed = is_purchased  # Compatibility
    db_book.borrow_count = db_book.purchase_count  # Compatibility
    return db_book

def delete_book(db: Session, book_id: str, owner_id: int):
    db_book = db.query(models.Book).filter(models.Book.id == book_id, models.Book.owner_id == owner_id).first()
    if db_book:
        # Also delete all purchase records for this book
        db.query(models.UserPurchasedBook).filter_by(book_id=book_id).delete()
        db.delete(db_book)
        db.commit()
        return True
    return False

# --- Review Operations ---
def create_review(db: Session, review: schemas.ReviewCreate, book_id: str):
    db_review = models.Review(
        **review.dict(), 
        book_id=book_id, 
        created_at=datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    )
    db.add(db_review)
    db.commit()
    db.refresh(db_review)
    return db_review

def get_reviews(db: Session, book_id: str):
    return db.query(models.Review).filter(models.Review.book_id == book_id).all()

def get_stats(db: Session, current_user_id: Optional[int]):
    sync_purchase_counts(db)
    total_items = db.query(models.Book).count()
    purchased_by_me = db.query(models.UserPurchasedBook).filter_by(user_id=current_user_id).count()
    available_items = total_items - purchased_by_me
    
    # Popularity stats
    total_purchase_count = db.query(func.sum(models.Book.purchase_count)).scalar() or 0
    
    most_purchased_genre_row = db.query(models.Book.genre, func.sum(models.Book.purchase_count).label('total'))\
        .group_by(models.Book.genre)\
        .order_by(func.sum(models.Book.purchase_count).desc())\
        .first()
    
    most_purchased_genre = most_purchased_genre_row[0] if most_purchased_genre_row else "N/A"
    
    return {
        "total_items": total_items,
        "purchased_items": purchased_by_me,
        "available_items": available_items,
        "most_purchased_genre": most_purchased_genre,
        "total_purchase_count": total_purchase_count
    }
