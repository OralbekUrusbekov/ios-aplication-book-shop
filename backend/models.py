from sqlalchemy import Column, Integer, String, Boolean, ForeignKey, Table
from sqlalchemy.orm import relationship
from database import Base

# Many-to-Many relationship table for purchases
class UserPurchasedBook(Base):
    __tablename__ = "user_purchased_books"
    user_id = Column(Integer, ForeignKey("users.id"), primary_key=True)
    book_id = Column(String, ForeignKey("books.id"), primary_key=True)

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    username = Column(String, unique=True, index=True)
    hashed_password = Column(String)
    full_name = Column(String)
    
    # Books created by the user
    created_books = relationship("Book", back_populates="owner")
    
    # Books purchased by the user
    purchased_books = relationship("Book", secondary="user_purchased_books", back_populates="purchasers")

class Book(Base):
    __tablename__ = "books"

    id = Column(String, primary_key=True, index=True)
    title_kk = Column(String)
    title_ru = Column(String)
    title_en = Column(String)
    author_kk = Column(String)
    author_ru = Column(String)
    author_en = Column(String)
    genre = Column(String)
    page_count = Column(Integer)
    description_kk = Column(String, nullable=True)
    description_ru = Column(String, nullable=True)
    description_en = Column(String, nullable=True)
    # Global purchase_count still exists to show popularity
    purchase_count = Column(Integer, default=0)
    image_url = Column(String, nullable=True)
    file_url = Column(String, nullable=True)
    
    owner_id = Column(Integer, ForeignKey("users.id"))
    
    owner = relationship("User", back_populates="created_books")
    reviews = relationship("Review", back_populates="book")
    
    # Users who purchased this book
    purchasers = relationship("User", secondary="user_purchased_books", back_populates="purchased_books")

class Review(Base):
    __tablename__ = "reviews"

    id = Column(Integer, primary_key=True, index=True)
    book_id = Column(String, ForeignKey("books.id"))
    rating = Column(Integer)
    comment = Column(String)
    created_at = Column(String)
    
    book = relationship("Book", back_populates="reviews")
