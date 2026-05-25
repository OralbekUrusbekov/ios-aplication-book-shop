from pydantic import BaseModel
from typing import Optional, List
from datetime import datetime

# --- User Schemas ---
class UserBase(BaseModel):
    username: str
    full_name: Optional[str] = None

class UserCreate(UserBase):
    password: str

class User(UserBase):
    id: int

    class Config:
        from_attributes = True

class Token(BaseModel):
    access_token: str
    token_type: str

class TokenData(BaseModel):
    username: Optional[str] = None

# --- Book Schemas ---
class ReviewBase(BaseModel):
    rating: int
    comment: str

class ReviewCreate(ReviewBase):
    pass

class Review(ReviewBase):
    id: int
    book_id: str
    created_at: str

    class Config:
        from_attributes = True

class BookBase(BaseModel):
    title_kk: str
    title_ru: str
    title_en: str
    author_kk: str
    author_ru: str
    author_en: str
    genre: str
    page_count: int
    description_kk: Optional[str] = None
    description_ru: Optional[str] = None
    description_en: Optional[str] = None

class BookCreate(BookBase):
    id: str
    image_url: Optional[str] = None
    file_url: Optional[str] = None

class BookUpdate(BaseModel):
    title_kk: Optional[str] = None
    title_ru: Optional[str] = None
    title_en: Optional[str] = None
    author_kk: Optional[str] = None
    author_ru: Optional[str] = None
    author_en: Optional[str] = None
    genre: Optional[str] = None
    page_count: Optional[int] = None
    description_kk: Optional[str] = None
    description_ru: Optional[str] = None
    description_en: Optional[str] = None
    is_purchased: Optional[bool] = None
    is_borrowed: Optional[bool] = None  # Compatibility
    purchase_count: Optional[int] = None
    borrow_count: Optional[int] = None  # Compatibility
    image_url: Optional[str] = None
    file_url: Optional[str] = None

class Book(BookBase):
    id: str
    is_purchased: bool = False
    purchase_count: int
    is_borrowed: bool = False  # Compatibility
    borrow_count: int = 0      # Compatibility
    owner_id: Optional[int] = None

    image_url: Optional[str] = None
    file_url: Optional[str] = None
    reviews: List[Review] = []

    class Config:
        from_attributes = True

class LibraryStats(BaseModel):
    total_items: int
    purchased_items: int
    available_items: int
    most_purchased_genre: str
    total_purchase_count: int

# --- AI Chat Schemas ---
class AIChatMessage(BaseModel):
    role: str
    content: str

class AIChatRequest(BaseModel):
    model: str
    messages: List[AIChatMessage]
