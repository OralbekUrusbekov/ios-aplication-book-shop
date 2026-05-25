# Book Shop Backend (FastAPI)

This is a FastAPI backend for the iOS Book Shop application.

## Setup

1. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```

2. Run the server:
   ```bash
   uvicorn backend.main:app --reload
   ```

## API Endpoints

- `GET /books/`: List all books
- `GET /books/{id}`: Get book details
- `POST /books/`: Add a new book
- `PUT /books/{id}`: Update book details
- `DELETE /books/{id}`: Remove a book
- `GET /stats/`: Get library statistics

## Database
Uses SQLite (`books.db`) for simplicity.
