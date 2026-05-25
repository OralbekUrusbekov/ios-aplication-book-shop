import CoreData
import Foundation

@objc(CachedUser)
final class CachedUser: NSManagedObject {
    @NSManaged var id: Int64
    @NSManaged var username: String
    @NSManaged var fullName: String?
    @NSManaged var books: Set<CachedBook>
}

@objc(CachedBook)
final class CachedBook: NSManagedObject {
    @NSManaged var id: String
    @NSManaged var titleKK: String
    @NSManaged var titleRU: String
    @NSManaged var titleEN: String
    @NSManaged var authorKK: String
    @NSManaged var authorRU: String
    @NSManaged var authorEN: String
    @NSManaged var genre: String
    @NSManaged var pageCount: Int64
    @NSManaged var isBorrowed: Bool
    @NSManaged var borrowCount: Int64
    @NSManaged var imageURL: String?
    @NSManaged var ownerId: Int64
    @NSManaged var cachedAt: Date
    @NSManaged var owner: CachedUser?
}

final class CoreDataStack {
    static let shared = CoreDataStack()

    let container: NSPersistentContainer

    var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    private init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "BookShopCache", managedObjectModel: Self.makeModel())

        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [description]
        }

        container.loadPersistentStores { _, error in
            if let error {
                assertionFailure("Core Data store failed to load: \(error.localizedDescription)")
            }
        }

        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    @MainActor
    func saveSnapshot(books: [APIBook], user: User?) {
        let context = viewContext
        let cachedUser = upsertUser(user, in: context)

        for book in books {
            let cachedBook = upsertBook(book, in: context)
            cachedBook.owner = cachedUser
        }

        saveIfNeeded(context)
    }

    @MainActor
    func fetchCachedBooks(for userId: Int64) -> [APIBook] {
        let request = NSFetchRequest<CachedBook>(entityName: "CachedBook")
        request.sortDescriptors = [NSSortDescriptor(key: "cachedAt", ascending: false)]
        request.predicate = NSPredicate(format: "owner.id == %lld", userId)

        do {
            return try viewContext.fetch(request).map { $0.asAPIBook }
        } catch {
            return []
        }
    }

    @MainActor
    func cachedBookCount() -> Int {
        let request = NSFetchRequest<CachedBook>(entityName: "CachedBook")
        return (try? viewContext.count(for: request)) ?? 0
    }

    @MainActor
    private func upsertUser(_ user: User?, in context: NSManagedObjectContext) -> CachedUser {
        let userId = Int64(user?.id ?? 0)
        let request = NSFetchRequest<CachedUser>(entityName: "CachedUser")
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %lld", userId)

        let cachedUser = (try? context.fetch(request).first) ?? CachedUser(context: context)
        cachedUser.id = userId
        cachedUser.username = user?.username ?? "guest"
        cachedUser.fullName = user?.full_name
        return cachedUser
    }

    @MainActor
    private func upsertBook(_ book: APIBook, in context: NSManagedObjectContext) -> CachedBook {
        let request = NSFetchRequest<CachedBook>(entityName: "CachedBook")
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "id == %@", book.id)

        let cachedBook = (try? context.fetch(request).first) ?? CachedBook(context: context)
        cachedBook.id = book.id
        cachedBook.titleKK = book.title_kk
        cachedBook.titleRU = book.title_ru
        cachedBook.titleEN = book.title_en
        cachedBook.authorKK = book.author_kk
        cachedBook.authorRU = book.author_ru
        cachedBook.authorEN = book.author_en
        cachedBook.genre = book.genre
        cachedBook.pageCount = Int64(book.page_count)
        cachedBook.isBorrowed = book.is_borrowed
        cachedBook.borrowCount = Int64(book.borrow_count)
        cachedBook.imageURL = book.image_url
        cachedBook.ownerId = Int64(book.owner_id ?? 0)
        cachedBook.cachedAt = Date()
        return cachedBook
    }

    @MainActor
    private func saveIfNeeded(_ context: NSManagedObjectContext) {
        guard context.hasChanges else { return }
        try? context.save()
    }

    private static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let userEntity = NSEntityDescription()
        userEntity.name = "CachedUser"
        userEntity.managedObjectClassName = NSStringFromClass(CachedUser.self)

        let bookEntity = NSEntityDescription()
        bookEntity.name = "CachedBook"
        bookEntity.managedObjectClassName = NSStringFromClass(CachedBook.self)

        let userId = attribute("id", .integer64AttributeType)
        let username = attribute("username", .stringAttributeType)
        let fullName = attribute("fullName", .stringAttributeType, optional: true)

        let bookId = attribute("id", .stringAttributeType)
        let titleKK = attribute("titleKK", .stringAttributeType)
        let titleRU = attribute("titleRU", .stringAttributeType)
        let titleEN = attribute("titleEN", .stringAttributeType)
        let authorKK = attribute("authorKK", .stringAttributeType)
        let authorRU = attribute("authorRU", .stringAttributeType)
        let authorEN = attribute("authorEN", .stringAttributeType)
        let genre = attribute("genre", .stringAttributeType)
        let pageCount = attribute("pageCount", .integer64AttributeType)
        let isBorrowed = attribute("isBorrowed", .booleanAttributeType)
        let borrowCount = attribute("borrowCount", .integer64AttributeType)
        let imageURL = attribute("imageURL", .stringAttributeType, optional: true)
        let ownerId = attribute("ownerId", .integer64AttributeType)
        let cachedAt = attribute("cachedAt", .dateAttributeType)

        let userBooks = NSRelationshipDescription()
        userBooks.name = "books"
        userBooks.destinationEntity = bookEntity
        userBooks.minCount = 0
        userBooks.maxCount = 0
        userBooks.deleteRule = .cascadeDeleteRule
        userBooks.isOptional = true

        let bookOwner = NSRelationshipDescription()
        bookOwner.name = "owner"
        bookOwner.destinationEntity = userEntity
        bookOwner.minCount = 0
        bookOwner.maxCount = 1
        bookOwner.deleteRule = .nullifyDeleteRule
        bookOwner.isOptional = true

        userBooks.inverseRelationship = bookOwner
        bookOwner.inverseRelationship = userBooks

        userEntity.properties = [userId, username, fullName, userBooks]
        bookEntity.properties = [
            bookId, titleKK, titleRU, titleEN, authorKK, authorRU, authorEN,
            genre, pageCount, isBorrowed, borrowCount, imageURL, ownerId,
            cachedAt, bookOwner
        ]

        model.entities = [userEntity, bookEntity]
        return model
    }

    private static func attribute(_ name: String, _ type: NSAttributeType, optional: Bool = false) -> NSAttributeDescription {
        let description = NSAttributeDescription()
        description.name = name
        description.attributeType = type
        description.isOptional = optional
        return description
    }
}

private extension CachedBook {
    var asAPIBook: APIBook {
        APIBook(
            id: id,
            title_kk: titleKK,
            title_ru: titleRU,
            title_en: titleEN,
            author_kk: authorKK,
            author_ru: authorRU,
            author_en: authorEN,
            genre: genre,
            page_count: Int(pageCount),
            is_borrowed: isBorrowed,
            borrow_count: Int(borrowCount),
            image_url: imageURL,
            file_url: nil,
            owner_id: ownerId == 0 ? nil : Int(ownerId),
            reviews: []
        )
    }
}
