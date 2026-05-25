import SwiftUI
import PhotosUI

struct EditBookView: View {
    let book: APIBook
    @ObservedObject var viewModel: LibraryViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var title_kk: String
    @State private var title_ru: String
    @State private var title_en: String
    @State private var author_kk: String
    @State private var author_ru: String
    @State private var author_en: String
    @State private var genre: String
    @State private var pageCount: String
    
    // Image selection
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var showingCamera = false
    @State private var coverMode = "upload"
    @State private var imageURL: String
    
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isUploading = false
    
    let genres = ["Роман", "Поэзия", "Драма", "Тарихи", "Фантастика", "Детектив", "Басқа"]
    
    init(book: APIBook, viewModel: LibraryViewModel) {
        self.book = book
        self.viewModel = viewModel
        _title_kk = State(initialValue: book.title_kk)
        _title_ru = State(initialValue: book.title_ru)
        _title_en = State(initialValue: book.title_en)
        _author_kk = State(initialValue: book.author_kk)
        _author_ru = State(initialValue: book.author_ru)
        _author_en = State(initialValue: book.author_en)
        _genre = State(initialValue: book.genre)
        _pageCount = State(initialValue: String(book.page_count))
        _imageURL = State(initialValue: book.image_url ?? "")
        _coverMode = State(initialValue: (book.image_url?.hasPrefix("http") == true) ? "link" : "upload")
    }
    
    var body: some View {
        NavigationView {
            Form {
                // Image Update Section
                Section(header: Text(viewModel.localizedString("cover"))) {
                    Picker(viewModel.localizedString("cover"), selection: $coverMode) {
                        Text(viewModel.localizedString("cover_upload")).tag("upload")
                        Text(viewModel.localizedString("cover_link")).tag("link")
                    }
                    .pickerStyle(.segmented)

                    if coverMode == "upload" {
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            HStack {
                                Image(systemName: "photo.badge.plus")
                                Text(viewModel.localizedString("choose_photo"))
                            }
                        }
                        .onChange(of: selectedItem) { _, newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                    selectedImageData = data
                                }
                            }
                        }

                        Button {
                            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                                showingCamera = true
                            } else {
                                alertMessage = viewModel.localizedString("camera_unavailable")
                                showingAlert = true
                            }
                        } label: {
                            HStack {
                                Image(systemName: "camera")
                                Text(viewModel.localizedString("take_photo"))
                            }
                        }

                        if let data = selectedImageData, let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 150)
                                .cornerRadius(10)
                        } else if let imgPath = book.image_url, let url = APIService.shared.getFullURL(for: imgPath) {
                            AsyncImage(url: url) { image in
                                image.resizable().scaledToFit()
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(height: 150)
                            .cornerRadius(10)
                        }
                    } else {
                        TextField(viewModel.localizedString("cover_url"), text: $imageURL)
                            .keyboardType(.URL)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()

                        if let url = URL(string: imageURL), !imageURL.isEmpty {
                            AsyncImage(url: url) { image in
                                image.resizable().scaledToFit()
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(height: 150)
                            .cornerRadius(10)
                        }
                    }
                }
                
                Section(header: Text(viewModel.localizedString("language") + ": Қазақша")) {
                    TextField("Атауы (KK)", text: $title_kk)
                    TextField("Авторы (KK)", text: $author_kk)
                }
                
                Section(header: Text(viewModel.localizedString("language") + ": Русский")) {
                    TextField("Название (RU)", text: $title_ru)
                    TextField("Автор (RU)", text: $author_ru)
                }
                
                Section(header: Text(viewModel.localizedString("language") + ": English")) {
                    TextField("Title (EN)", text: $title_en)
                    TextField("Author (EN)", text: $author_en)
                }
                
                Section {
                    Button(action: {
                        Task {
                            await saveChanges()
                        }
                    }) {
                        if isUploading {
                            ProgressView()
                        } else {
                            Text(viewModel.localizedString("save"))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundColor(AppTheme.primary)
                    .disabled(isUploading)
                }
            }
            .navigationTitle(viewModel.localizedString("edit_book"))
            .navigationBarItems(trailing: Button(viewModel.localizedString("cancel")) {
                presentationMode.wrappedValue.dismiss()
            })
            .alert(isPresented: $showingAlert) {
                Alert(
                    title: Text(viewModel.localizedString("message")),
                    message: Text(alertMessage),
                    dismissButton: .default(Text(viewModel.localizedString("ok")))
                )
            }
            .sheet(isPresented: $showingCamera) {
                CameraImagePicker(imageData: $selectedImageData)
            }
        }
    }
    
    private func saveChanges() async {
        isUploading = true
        let pages = Int(pageCount) ?? 0
        let titles = ["kk": title_kk, "ru": title_ru, "en": title_en]
        let authors = ["kk": author_kk, "ru": author_ru, "en": author_en]
        
        await viewModel.updateBook(
            id: book.id,
            titles: titles,
            authors: authors,
            genre: genre,
            pageCount: pages,
            imageURL: coverMode == "link" ? imageURL : nil
        )
        
        if coverMode == "upload", let imageData = selectedImageData {
            do {
                _ = try await APIService.shared.uploadImage(bookId: book.id, imageData: imageData)
            } catch {
                if viewModel.handleUnauthorized(error) {
                    isUploading = false
                    presentationMode.wrappedValue.dismiss()
                    return
                }
                print("Image update failed: \(error)")
            }
        }
        
        await viewModel.refreshData()
        
        isUploading = false
        presentationMode.wrappedValue.dismiss()
    }
}
