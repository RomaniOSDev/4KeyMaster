//
//  AddProductView.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import SwiftUI
import PhotosUI

private let iconOptions = [
    "key.fill", "desktopcomputer", "laptopcomputer", "paintbrush.fill",
    "film.fill", "music.note", "doc.fill", "envelope.fill",
    "gamecontroller.fill", "hammer.fill", "wrench.fill", "star.fill"
]

struct AddProductView: View {
    @StateObject private var viewModel: AddProductViewModel
    @StateObject private var storage = KeysStorage.shared
    @State private var showImagePicker = false
    @State private var showCamera = false
    let onDismiss: () -> Void

    init(existingProduct: Product? = nil, onDismiss: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: AddProductViewModel(editing: existingProduct))
        self.onDismiss = onDismiss
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ZStack {
                    Color.keyBackground
                    LinearGradient(
                        colors: [Color.keyActive.opacity(0.06), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .center
                    )
                }
                .ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        productSection
                        if !viewModel.isEditing {
                            firstKeySection
                        }
                        buttons
                    }
                    .padding()
                }
            }
            .navigationTitle(viewModel.isEditing ? "Edit Product" : "New Product")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.keyBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        onDismiss()
                    }
                    .foregroundStyle(Color.keyWarning)
                }
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: $viewModel.productImage)
            }
            .sheet(isPresented: $showCamera) {
                CameraPicker(image: $viewModel.productImage)
            }
        }
    }

    private var productSection: some View {
        Group {
            Text("Product name")
                .font(.caption)
                .foregroundStyle(Color.keyActive)
            TextField("Adobe Creative Cloud", text: $viewModel.productName)
                .foregroundStyle(.white)
                .tint(Color.keyActive)
                .padding(12)
                .background(Color.white.opacity(0.1))
                .cornerRadius(10)

            Text("Icon or photo")
                .font(.caption)
                .foregroundStyle(Color.keyActive)
            HStack(spacing: 12) {
                if let image = viewModel.productImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    Button("Remove") {
                        viewModel.productImage = nil
                    }
                    .foregroundStyle(Color.keyWarning)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 8) {
                        ForEach(iconOptions, id: \.self) { name in
                            Button {
                                viewModel.productIcon = name
                            } label: {
                                Image(systemName: name)
                                    .font(.title2)
                                    .foregroundStyle(viewModel.productIcon == name ? Color.keyActive : .white.opacity(0.6))
                                    .frame(width: 44, height: 44)
                                    .background(viewModel.productIcon == name ? Color.keyActive.opacity(0.2) : Color.clear)
                                    .cornerRadius(10)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                Button {
                    showImagePicker = true
                } label: {
                    Label("Photo Library", systemImage: "photo")
                        .foregroundStyle(Color.keyActive)
                }
                Button {
                    showCamera = true
                } label: {
                    Label("Camera", systemImage: "camera")
                        .foregroundStyle(Color.keyActive)
                }
            }

            Text("Vendor / Support URL")
                .font(.caption)
                .foregroundStyle(Color.keyActive)
            TextField("https://...", text: $viewModel.vendorURL)
                .foregroundStyle(.white)
                .tint(Color.keyActive)
                .keyboardType(.URL)
                .autocapitalization(.none)
                .padding(12)
                .background(Color.white.opacity(0.1))
                .cornerRadius(10)

            Text("Folder")
                .font(.caption)
                .foregroundStyle(Color.keyActive)
            Picker("Folder", selection: $viewModel.folderId) {
                Text("None").tag(nil as UUID?)
                ForEach(storage.folders) { folder in
                    Text(folder.name).tag(folder.id as UUID?)
                }
            }
            .pickerStyle(.menu)
            .tint(Color.keyActive)

            Toggle("Favorite", isOn: $viewModel.isFavorite)
                .tint(Color.keyActive)
                .foregroundStyle(.white)
        }
    }

    private var firstKeySection: some View {
        Group {
            Text("First key (optional)")
                .font(.headline)
                .foregroundStyle(Color.keyActive)
            Toggle("Add a key now", isOn: $viewModel.addFirstKey)
                .tint(Color.keyActive)
                .foregroundStyle(.white)
            if viewModel.addFirstKey {
                Text("License key")
                    .font(.caption)
                    .foregroundStyle(Color.keyActive)
                TextField("XXXX-XXXX-XXXX", text: $viewModel.firstKeyLicenseKey)
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(.white)
                    .tint(Color.keyActive)
                    .padding(12)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)
                Picker("Type", selection: $viewModel.firstKeyType) {
                    ForEach(LicenseType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.menu)
                .tint(Color.keyActive)
                DatePicker("Purchase date", selection: $viewModel.firstKeyPurchaseDate, displayedComponents: .date)
                    .tint(Color.keyActive)
                    .foregroundStyle(.white)
                Toggle("Has expiry", isOn: $viewModel.firstKeyHasExpiry)
                    .tint(Color.keyActive)
                    .foregroundStyle(.white)
                if viewModel.firstKeyHasExpiry {
                    DatePicker("Expiry", selection: $viewModel.firstKeyExpiryDate, displayedComponents: .date)
                        .tint(Color.keyActive)
                        .foregroundStyle(.white)
                }
                Stepper("Seats: \(viewModel.firstKeyTotalSeats)", value: $viewModel.firstKeyTotalSeats, in: 1...999)
                    .tint(Color.keyActive)
                    .foregroundStyle(.white)
                Text("Tags (comma-separated)")
                    .font(.caption)
                    .foregroundStyle(Color.keyActive)
                TextField("design, subscription", text: $viewModel.firstKeyTagsString)
                    .foregroundStyle(.white)
                    .tint(Color.keyActive)
                    .padding(12)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)
                Text("Notes")
                    .font(.caption)
                    .foregroundStyle(Color.keyActive)
                TextEditor(text: $viewModel.firstKeyNotes)
                    .foregroundStyle(.white)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 60)
                    .padding(8)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)
            }
        }
    }

    private var buttons: some View {
        Button {
            viewModel.save()
            onDismiss()
        } label: {
            Text("Save")
                .fontWeight(.semibold)
                .foregroundStyle(Color.keyBackground)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.keyActive)
                .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 1
        let vc = PHPickerViewController(configuration: config)
        vc.delegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.dismiss()
            guard let provider = results.first?.itemProvider, provider.canLoadObject(ofClass: UIImage.self) else { return }
            provider.loadObject(ofClass: UIImage.self) { [parent] obj, _ in
                DispatchQueue.main.async {
                    parent.image = obj as? UIImage
                }
            }
        }
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let vc = UIImagePickerController()
        vc.sourceType = .camera
        vc.delegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            parent.image = info[.originalImage] as? UIImage
            parent.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

#Preview {
    AddProductView(onDismiss: {})
}
