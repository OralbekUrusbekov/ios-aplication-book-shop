from urllib.parse import quote_plus
import sqlite3
from pathlib import Path

DB_PATH = Path(__file__).with_name("books.db")


def cover_from_openlibrary_id(cover_id: int) -> str:
    return f"https://covers.openlibrary.org/b/id/{cover_id}-L.jpg"


def cover_placeholder(title: str, accent: str = "0A84FF") -> str:
    text = quote_plus(title[:34])
    return f"https://placehold.co/600x900/{accent}/FFFFFF/png?text={text}"


def book(code, title, author, genre, pages, cover=None, accent="0A84FF"):
    return {
        "id": code,
        "title_kk": title,
        "title_ru": title,
        "title_en": title,
        "author_kk": author,
        "author_ru": author,
        "author_en": author,
        "genre": genre,
        "page_count": pages,
        "description_kk": f"{title} - {genre} жанрындағы каталог кітабы.",
        "description_ru": f"{title} - книга в жанре {genre}.",
        "description_en": f"{title} is a catalog book in the {genre} genre.",
        "image_url": cover or cover_placeholder(title, accent),
    }


BOOKS = [
    # Қазақ әдебиеті
    book("KAZ001", "Абай жолы", "Мұхтар Әуезов", "Қазақ әдебиеті", 832, cover_placeholder("Абай жолы", "1E88E5")),
    book("KAZ002", "Қан мен тер", "Әбдіжәміл Нұрпейісов", "Қазақ әдебиеті", 768, cover_placeholder("Қан мен тер", "006B5F")),
    book("KAZ003", "Көшпенділер", "Ілияс Есенберлин", "Қазақ әдебиеті", 688, cover_placeholder("Көшпенділер", "795548")),
    book("KAZ004", "Ұлпан", "Ғабит Мүсірепов", "Қазақ әдебиеті", 320, cover_placeholder("Ұлпан", "7B1FA2")),
    book("KAZ005", "Ботагөз", "Сәбит Мұқанов", "Қазақ әдебиеті", 456, cover_placeholder("Ботагөз", "3949AB")),
    book("KAZ006", "Менің атым Қожа", "Бердібек Соқпақбаев", "Қазақ әдебиеті", 176, cover_placeholder("Менің атым Қожа", "00897B")),
    book("KAZ007", "Көксерек", "Мұхтар Әуезов", "Қазақ әдебиеті", 128, cover_placeholder("Көксерек", "455A64")),
    book("KAZ008", "Қараш-Қараш оқиғасы", "Мұхтар Әуезов", "Қазақ әдебиеті", 160, cover_placeholder("Қараш-Қараш", "5D4037")),
    book("KAZ009", "Ақан сері", "Сәкен Жүнісов", "Қазақ әдебиеті", 416, cover_placeholder("Ақан сері", "C2185B")),
    book("KAZ010", "Қар қызы", "Оралхан Бөкей", "Қазақ әдебиеті", 240, cover_placeholder("Қар қызы", "546E7A")),

    # Шетел әдебиеті
    book("FOR001", "The Alchemist", "Paulo Coelho", "Шетел әдебиеті", 208, cover_from_openlibrary_id(7414780)),
    book("FOR002", "To Kill a Mockingbird", "Harper Lee", "Шетел әдебиеті", 336, cover_from_openlibrary_id(14351077)),
    book("FOR003", "1984", "George Orwell", "Шетел әдебиеті", 328, cover_from_openlibrary_id(9267242)),
    book("FOR004", "Pride and Prejudice", "Jane Austen", "Шетел әдебиеті", 432, cover_from_openlibrary_id(14348537)),
    book("FOR005", "The Great Gatsby", "F. Scott Fitzgerald", "Шетел әдебиеті", 180, cover_from_openlibrary_id(10590366)),
    book("FOR006", "Moby-Dick", "Herman Melville", "Шетел әдебиеті", 720, cover_from_openlibrary_id(10544254)),
    book("FOR007", "Jane Eyre", "Charlotte Bronte", "Шетел әдебиеті", 532, cover_from_openlibrary_id(8235363)),
    book("FOR008", "The Catcher in the Rye", "J. D. Salinger", "Шетел әдебиеті", 277, cover_from_openlibrary_id(9273490)),
    book("FOR009", "War and Peace", "Leo Tolstoy", "Шетел әдебиеті", 1225, cover_from_openlibrary_id(12621906)),
    book("FOR010", "Crime and Punishment", "Fyodor Dostoevsky", "Шетел әдебиеті", 671, cover_from_openlibrary_id(9411873)),

    # Мотивациялық
    book("MOT001", "Atomic Habits", "James Clear", "Мотивациялық", 320, cover_from_openlibrary_id(12539702)),
    book("MOT002", "The 7 Habits of Highly Effective People", "Stephen R. Covey", "Мотивациялық", 381, cover_from_openlibrary_id(10079937)),
    book("MOT003", "Think and Grow Rich", "Napoleon Hill", "Мотивациялық", 238, cover_from_openlibrary_id(14542536)),
    book("MOT004", "The Power of Now", "Eckhart Tolle", "Мотивациялық", 236, cover_from_openlibrary_id(551262)),
    book("MOT005", "The Subtle Art of Not Giving a F*ck", "Mark Manson", "Мотивациялық", 224, cover_from_openlibrary_id(8231990)),
    book("MOT006", "Deep Work", "Cal Newport", "Мотивациялық", 304, cover_from_openlibrary_id(7988607)),
    book("MOT007", "Grit", "Angela Duckworth", "Мотивациялық", 352, cover_from_openlibrary_id(7438753)),
    book("MOT008", "Mindset", "Carol S. Dweck", "Мотивациялық", 320, cover_from_openlibrary_id(746414)),
    book("MOT009", "Start With Why", "Simon Sinek", "Мотивациялық", 256, cover_from_openlibrary_id(6395237)),
    book("MOT010", "The Power of Habit", "Charles Duhigg", "Мотивациялық", 371, cover_from_openlibrary_id(9078085)),

    # Фантастика
    book("SCI001", "Dune", "Frank Herbert", "Фантастика", 688, cover_from_openlibrary_id(11481354)),
    book("SCI002", "Foundation", "Isaac Asimov", "Фантастика", 255, cover_from_openlibrary_id(14612610)),
    book("SCI003", "Neuromancer", "William Gibson", "Фантастика", 271, cover_from_openlibrary_id(283860)),
    book("SCI004", "The Martian", "Andy Weir", "Фантастика", 369, cover_from_openlibrary_id(11447888)),
    book("SCI005", "Fahrenheit 451", "Ray Bradbury", "Фантастика", 249, cover_from_openlibrary_id(12993656)),
    book("SCI006", "Brave New World", "Aldous Huxley", "Фантастика", 311, cover_from_openlibrary_id(8231823)),
    book("SCI007", "The Left Hand of Darkness", "Ursula K. Le Guin", "Фантастика", 304, cover_from_openlibrary_id(10618463)),
    book("SCI008", "Ender's Game", "Orson Scott Card", "Фантастика", 324, cover_from_openlibrary_id(12996033)),
    book("SCI009", "Hyperion", "Dan Simmons", "Фантастика", 482, cover_from_openlibrary_id(380332)),
    book("SCI010", "The Time Machine", "H. G. Wells", "Фантастика", 118, cover_from_openlibrary_id(9009316)),

    # Психология
    book("PSY001", "Thinking, Fast and Slow", "Daniel Kahneman", "Психология", 499, cover_from_openlibrary_id(13290711)),
    book("PSY002", "Man and His Symbols", "Carl G. Jung", "Психология", 432, cover_from_openlibrary_id(6534585)),
    book("PSY003", "Influence", "Robert B. Cialdini", "Психология", 336, cover_from_openlibrary_id(431011)),
    book("PSY004", "Emotional Intelligence", "Daniel Goleman", "Психология", 352, cover_from_openlibrary_id(1359485)),
    book("PSY005", "Flow", "Mihaly Csikszentmihalyi", "Психология", 336, cover_from_openlibrary_id(11041932)),
    book("PSY006", "The Body Keeps the Score", "Bessel van der Kolk", "Психология", 464, cover_from_openlibrary_id(8315367)),
    book("PSY007", "Quiet", "Susan Cain", "Психология", 368, cover_from_openlibrary_id(7079753)),
    book("PSY008", "Games People Play", "Eric Berne", "Психология", 216, cover_from_openlibrary_id(8281189)),
    book("PSY009", "The Interpretation of Dreams", "Sigmund Freud", "Психология", 688, cover_from_openlibrary_id(234730)),
    book("PSY010", "The Man Who Mistook His Wife for a Hat", "Oliver Sacks", "Психология", 256, cover_from_openlibrary_id(6986188)),

    # Әдебиет
    book("LIT001", "The Little Prince", "Antoine de Saint-Exupery", "Әдебиет", 96, cover_placeholder("The Little Prince", "F9A825")),
    book("LIT002", "The Master and Margarita", "Mikhail Bulgakov", "Әдебиет", 384, cover_placeholder("Master and Margarita", "512DA8")),
    book("LIT003", "One Hundred Years of Solitude", "Gabriel Garcia Marquez", "Әдебиет", 417, cover_placeholder("100 Years of Solitude", "2E7D32")),
    book("LIT004", "The Stranger", "Albert Camus", "Әдебиет", 123, cover_placeholder("The Stranger", "37474F")),
    book("LIT005", "Siddhartha", "Hermann Hesse", "Әдебиет", 152, cover_placeholder("Siddhartha", "8D6E63")),
    book("LIT006", "The Old Man and the Sea", "Ernest Hemingway", "Әдебиет", 127, cover_placeholder("Old Man and the Sea", "0277BD")),
    book("LIT007", "Beloved", "Toni Morrison", "Әдебиет", 324, cover_placeholder("Beloved", "AD1457")),
    book("LIT008", "The Kite Runner", "Khaled Hosseini", "Әдебиет", 371, cover_placeholder("The Kite Runner", "795548")),
    book("LIT009", "Norwegian Wood", "Haruki Murakami", "Әдебиет", 296, cover_placeholder("Norwegian Wood", "6D4C41")),
    book("LIT010", "The Book Thief", "Markus Zusak", "Әдебиет", 552, cover_placeholder("The Book Thief", "263238")),

    # Ужас
    book("HOR001", "Dracula", "Bram Stoker", "Ужас", 418, cover_from_openlibrary_id(12216503)),
    book("HOR002", "Frankenstein", "Mary Shelley", "Ужас", 280, cover_from_openlibrary_id(12356249)),
    book("HOR003", "It", "Stephen King", "Ужас", 1138, cover_from_openlibrary_id(8569284)),
    book("HOR004", "The Shining", "Stephen King", "Ужас", 447, cover_from_openlibrary_id(12376585)),
    book("HOR005", "The Haunting of Hill House", "Shirley Jackson", "Ужас", 246, cover_from_openlibrary_id(4289014)),
    book("HOR006", "The Exorcist", "William Peter Blatty", "Ужас", 385, cover_from_openlibrary_id(12715730)),
    book("HOR007", "Bird Box", "Josh Malerman", "Ужас", 272, cover_from_openlibrary_id(11377399)),
    book("HOR008", "Mexican Gothic", "Silvia Moreno-Garcia", "Ужас", 320, cover_placeholder("Mexican Gothic", "6A1B9A")),
    book("HOR009", "The Call of Cthulhu", "H. P. Lovecraft", "Ужас", 96, cover_from_openlibrary_id(10102400)),
    book("HOR010", "The Turn of the Screw", "Henry James", "Ужас", 128, cover_from_openlibrary_id(181493)),

    # Приключение
    book("ADV001", "Treasure Island", "Robert Louis Stevenson", "Приключение", 240, cover_from_openlibrary_id(13859660)),
    book("ADV002", "The Count of Monte Cristo", "Alexandre Dumas", "Приключение", 1276, cover_from_openlibrary_id(14566393)),
    book("ADV003", "Robinson Crusoe", "Daniel Defoe", "Приключение", 320, cover_from_openlibrary_id(368541)),
    book("ADV004", "The Three Musketeers", "Alexandre Dumas", "Приключение", 625, cover_from_openlibrary_id(11929973)),
    book("ADV005", "Around the World in Eighty Days", "Jules Verne", "Приключение", 256, cover_from_openlibrary_id(6976035)),
    book("ADV006", "Journey to the Center of the Earth", "Jules Verne", "Приключение", 240, cover_from_openlibrary_id(5890987)),
    book("ADV007", "The Hobbit", "J. R. R. Tolkien", "Приключение", 310, cover_from_openlibrary_id(14627509)),
    book("ADV008", "Life of Pi", "Yann Martel", "Приключение", 354, cover_from_openlibrary_id(12840573)),
    book("ADV009", "The Adventures of Tom Sawyer", "Mark Twain", "Приключение", 274, cover_from_openlibrary_id(12043351)),
    book("ADV010", "King Solomon's Mines", "H. Rider Haggard", "Приключение", 320, cover_from_openlibrary_id(8665393)),
]


def seed_catalog():
    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()

    cur.execute("SELECT id FROM users WHERE username = 'admin' LIMIT 1")
    row = cur.fetchone()
    if row is None:
        cur.execute("SELECT id FROM users ORDER BY id LIMIT 1")
        row = cur.fetchone()
    owner_id = row[0] if row else None

    cur.execute("DELETE FROM reviews")
    cur.execute("DELETE FROM user_purchased_books")
    cur.execute("DELETE FROM books")

    for index, item in enumerate(BOOKS):
        cur.execute(
            """
            INSERT INTO books (
                id, title_kk, title_ru, title_en,
                author_kk, author_ru, author_en,
                genre, page_count,
                description_kk, description_ru, description_en,
                purchase_count, image_url, file_url, owner_id
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                item["id"], item["title_kk"], item["title_ru"], item["title_en"],
                item["author_kk"], item["author_ru"], item["author_en"],
                item["genre"], item["page_count"],
                item["description_kk"], item["description_ru"], item["description_en"],
                index % 7, item["image_url"], None, owner_id,
            ),
        )

    conn.commit()
    conn.close()
    print(f"Seeded {len(BOOKS)} books into {DB_PATH}. Owner id: {owner_id}")


if __name__ == "__main__":
    seed_catalog()
