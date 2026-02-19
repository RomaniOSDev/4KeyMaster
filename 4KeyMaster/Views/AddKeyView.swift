//
//  AddKeyView.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import SwiftUI

private let iconOptions = [
    "key.fill", "desktopcomputer", "laptopcomputer", "paintbrush.fill",
    "film.fill", "music.note", "doc.fill", "envelope.fill",
    "gamecontroller.fill", "hammer.fill", "wrench.fill", "star.fill"
]

struct AddKeyView: View {
    @StateObject private var viewModel: AddKeyViewModel
    @StateObject private var storage = KeysStorage.shared
    let onDismiss: () -> Void

    init(existingKey: LicenseKey? = nil, productId: UUID? = nil, productName: String? = nil, onDismiss: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: AddKeyViewModel(editing: existingKey, productId: productId, productName: productName))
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
                        if !viewModel.isAddingToProduct { section1 }
                        if !viewModel.isAddingToProduct { folderSection }
                        section2
                        section3
                        section4
                        section5
                        buttons
                    }
                    .padding()
                }
            }
            .navigationTitle(viewModel.isEditing ? "Edit Key" : (viewModel.isAddingToProduct ? "Add Key" : "New Key"))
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
        }
    }

    private var section1: some View {
        Group {
            Text("Product name")
                .font(.caption)
                .foregroundStyle(Color.keyActive)
            TextField("Adobe Photoshop", text: $viewModel.productName)
                .foregroundStyle(.white)
                .tint(Color.keyActive)
                .padding(12)
                .background(Color.white.opacity(0.1))
                .cornerRadius(10)

            Text("Icon")
                .font(.caption)
                .foregroundStyle(Color.keyActive)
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

            Text("License key")
                .font(.caption)
                .foregroundStyle(Color.keyActive)
            HStack {
                if viewModel.isKeyVisible {
                    TextField("XXXX-XXXX-XXXX", text: $viewModel.licenseKey)
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.white)
                        .tint(Color.keyActive)
                } else {
                    SecureField("XXXX-XXXX-XXXX", text: $viewModel.licenseKey)
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.white)
                        .tint(Color.keyActive)
                }
                Button {
                    viewModel.isKeyVisible.toggle()
                } label: {
                    Image(systemName: viewModel.isKeyVisible ? "eye.slash" : "eye")
                        .foregroundStyle(Color.keyActive)
                }
            }
            .padding(12)
            .background(Color.white.opacity(0.1))
            .cornerRadius(10)
        }
    }

    private var folderSection: some View {
        Group {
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
        }
    }

    private var section2: some View {
        Group {
            Text("License type")
                .font(.caption)
                .foregroundStyle(Color.keyActive)
            Picker("Type", selection: $viewModel.licenseType) {
                ForEach(LicenseType.allCases, id: \.self) { type in
                    Text(type.rawValue).tag(type)
                }
            }
            .pickerStyle(.menu)
            .tint(Color.keyActive)

            DatePicker("Purchase date", selection: $viewModel.purchaseDate, displayedComponents: .date)
                .tint(Color.keyActive)
                .foregroundStyle(.white)

            Toggle("Has expiry date", isOn: $viewModel.hasExpiryDate)
                .tint(Color.keyActive)
                .foregroundStyle(.white)
            if viewModel.hasExpiryDate {
                DatePicker("Expiry date", selection: $viewModel.expiryDate, displayedComponents: .date)
                    .tint(Color.keyActive)
                    .foregroundStyle(.white)
            }
        }
    }

    private var section3: some View {
        Group {
            Stepper("Total seats: \(viewModel.totalSeats)", value: $viewModel.totalSeats, in: 1...999)
                .tint(Color.keyActive)
                .foregroundStyle(.white)
            Stepper("Used: \(viewModel.usedSeats)", value: $viewModel.usedSeats, in: 0...viewModel.totalSeats)
                .tint(Color.keyActive)
                .foregroundStyle(.white)
        }
    }

    private var section4: some View {
        Group {
            Text("Tags (comma-separated)")
                .font(.caption)
                .foregroundStyle(Color.keyActive)
            TextField("design, video, office", text: $viewModel.tagsString)
                .foregroundStyle(.white)
                .tint(Color.keyActive)
                .padding(12)
                .background(Color.white.opacity(0.1))
                .cornerRadius(10)
            if !viewModel.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(viewModel.tags, id: \.self) { tag in
                            Text(tag)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.keyActive.opacity(0.2))
                                .foregroundStyle(Color.keyActive)
                                .cornerRadius(8)
                        }
                    }
                }
            }
        }
    }

    private var section5: some View {
        Group {
            Text("Notes")
                .font(.caption)
                .foregroundStyle(Color.keyActive)
            TextEditor(text: $viewModel.notes)
                .foregroundStyle(.white)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 80)
                .padding(8)
                .background(Color.white.opacity(0.1))
                .cornerRadius(10)
        }
    }

    private var buttons: some View {
        VStack(spacing: 12) {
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
}

#Preview {
    AddKeyView(onDismiss: {})
}
