import SwiftUI
import PhotosUI

struct AddBookView: View {
    @ObservedObject var viewModel: LibraryViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var id = ""
    @State private var title_kk = ""
    @State private var title_ru = ""
    @State private var title_en = ""
    @State private var author_kk = ""
    @State private var author_ru = ""
    @State private var author_en = ""
    @State private var genre = "Роман"
    @State private var pageCount = ""
    
    // Image selection
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var showingCamera = false
    @State private var coverMode = "upload"
    @State private var imageURL = ""
    
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isUploading = false
    
    let genres = ["Роман", "Поэзия", "Драма", "Тарихи", "Фантастика", "Детектив", "Басқа"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text(viewModel.localizedString("add_book"))) {
                    TextField("ID *", text: $id)
                        .autocapitalization(.allCharacters)
                }
                
                // Image Picker Section
                Section(header: Text(viewModel.localizedString("cover"))) {
                    Picker(viewModel.localizedString("cover"), selection: $coverMode) {
                        Text(viewModel.localizedString("cover_upload")).tag("upload")
                        Text(viewModel.localizedString("cover_link")).tag("link")
                    }
                    .pickerStyle(.segmented)

                    if coverMode == "upload" {
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            HStack {
                                Image(systemName: "photo.on.rectangle")
                                Text(selectedImageData == nil ? viewModel.localizedString("choose_photo") : viewModel.localizedString("photo_selected"))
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
                                .padding(.vertical, 5)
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
                    TextField("Атауы (KK) *", text: $title_kk)
                    TextField("Авторы (KK)", text: $author_kk)
                }
                
                Section(header: Text(viewModel.localizedString("language") + ": Русский")) {
                    TextField("Название (RU) *", text: $title_ru)
                    TextField("Автор (RU)", text: $author_ru)
                }
                
                Section(header: Text(viewModel.localizedString("language") + ": English")) {
                    TextField("Title (EN) *", text: $title_en)
                    TextField("Author (EN)", text: $author_en)
                }
                
                Section(header: Text("Сипаттама")) {
                    Picker("Жанр", selection: $genre) {
                        ForEach(genres, id: \.self) { genre in
                            Text(genre).tag(genre)
                        }
                    }
                    
                    TextField("Бет саны", text: $pageCount)
                        .keyboardType(.numberPad)
                }
                
                Section {
                    Button(action: {
                        Task {
                            await addBook()
                        }
                    }) {
                        if isUploading {
                            ProgressView()
                        } else {
                            Text(viewModel.localizedString("add_book"))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundColor(AppTheme.primary)
                    .disabled(isUploading)
                }
            }
            .navigationTitle(viewModel.localizedString("add_book"))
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
    
    private func addBook() async {
        if id.isEmpty || title_kk.isEmpty || title_ru.isEmpty || title_en.isEmpty {
            alertMessage = viewModel.localizedString("required_error")
            showingAlert = true
            return
        }
        
        isUploading = true
        
        let pages = Int(pageCount) ?? 0
        let titles = ["kk": title_kk, "ru": title_ru, "en": title_en]
        let authors = ["kk": author_kk, "ru": author_ru, "en": author_en]
        
        do {
            await viewModel.addBook(
                id: id.uppercased(),
                titles: titles,
                authors: authors,
                genre: genre,
                pageCount: pages,
                imageURL: coverMode == "link" ? imageURL : nil
            )
            
            // 2. Upload image if selected
            if coverMode == "upload", let imageData = selectedImageData {
                _ = try await APIService.shared.uploadImage(bookId: id.uppercased(), imageData: imageData)
            }
            
            // 3. Refresh the list
            await viewModel.refreshData()
            
            isUploading = false
            presentationMode.wrappedValue.dismiss()
            
        } catch {
            isUploading = false
            if viewModel.handleUnauthorized(error) {
                presentationMode.wrappedValue.dismiss()
                return
            }
            alertMessage = "Қате: \(error.localizedDescription)\nСервер қосулы екенін тексеріңіз."
            showingAlert = true
        }
    }
}
