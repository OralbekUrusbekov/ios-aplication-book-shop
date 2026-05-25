from database import SessionLocal, engine
import models, schemas, auth
import uuid

def seed():
    models.Base.metadata.create_all(bind=engine)
    db = SessionLocal()
    
    # 1. Create a default user if none exists
    admin_user = db.query(models.User).filter_by(username="admin").first()
    if not admin_user:
        hashed_pw = auth.get_password_hash("admin123")
        admin_user = models.User(
            username="admin",
            hashed_password=hashed_pw,
            full_name="Administrator"
        )
        db.add(admin_user)
        db.commit()
        db.refresh(admin_user)
        print(f"Created user: {admin_user.username}")

    # 2. Seed books
    if db.query(models.Book).count() > 0:
        print("Database already has books.")
    else:
        sample_books = [
            {
                "id": "B001",
                "title_kk": "Абай жолы",
                "title_ru": "Путь Абая",
                "title_en": "The Path of Abai",
                "author_kk": "Мұхтар Әуезов",
                "author_ru": "Мухтар Ауэзов",
                "author_en": "Mukhtar Auezov",
                "genre": "Роман",
                "page_count": 500,
                "description_kk": "Қазақ әдебиетінің классикасы, Абай Құнанбаевтың өмірі туралы эпопея.",
                "description_ru": "Классика казахской литературы, эпопея о жизни Абая Кунанбаева.",
                "description_en": "A classic of Kazakh literature, an epic about the life of Abai Kunanbayev.",
                "purchase_count": 10,
                "owner_id": admin_user.id
            },
            {
                "id": "B002",
                "title_kk": "Қан мен тер",
                "title_ru": "Кровь и пот",
                "title_en": "Blood and Sweat",
                "author_kk": "Әбдіжәміл Нұрпейісов",
                "author_ru": "Абдижамил Нурпеисов",
                "author_en": "Abdizhamil Nurpeisov",
                "genre": "Драма",
                "page_count": 450,
                "description_kk": "Арал тағдыры және адамдардың қатал тағдыры туралы трилогия.",
                "description_ru": "Трилогия о судьбе Арала и суровых судьбах людей.",
                "description_en": "A trilogy about the fate of the Aral Sea and the harsh fates of people.",
                "purchase_count": 5,
                "owner_id": admin_user.id
            },
            {
                "id": "B003",
                "title_kk": "Көшпенділер",
                "title_ru": "Кочевники",
                "title_en": "The Nomads",
                "author_kk": "Ілияс Есенберлин",
                "author_ru": "Ильяс Есенберлин",
                "author_en": "Ilyas Esenberlin",
                "genre": "Тарихи",
                "page_count": 600,
                "description_kk": "Қазақ хандығының құрылуы мен қалыптасуы туралы тарихи роман.",
                "description_ru": "Исторический роман о создании и становлении Казахского ханства.",
                "description_en": "A historical novel about the creation and formation of the Kazakh Khanate.",
                "purchase_count": 8,
                "owner_id": admin_user.id
            }
        ]

        for book_data in sample_books:
            db_book = models.Book(**book_data)
            db.add(db_book)
        
        db.commit()
        print("Seeded books.")

    # 3. Add a sample review
    if db.query(models.Review).count() == 0:
        review = models.Review(
            book_id="B001",
            rating=5,
            comment="Тамаша кітап! Керемет жазылған.",
            created_at="2024-01-01 12:00:00"
        )
        db.add(review)
        db.commit()
        print("Seeded review.")
    
    db.close()
    print("Database seeding completed!")

if __name__ == "__main__":
    seed()

