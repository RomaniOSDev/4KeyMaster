//
//  KeyVaultView.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import SwiftUI

struct KeyVaultView: View {
    @StateObject private var viewModel = KeyVaultViewModel()
    @StateObject private var storage = KeysStorage.shared
    @State private var showAddKey = false
    @State private var showAddProduct = false
    @State private var selectedKey: LicenseKey?
    @State private var selectedProduct: Product?
    @State private var keyToDelete: LicenseKey?
    @State private var productToDelete: Product?
    @State private var newFolderName = ""
    @State private var showNewFolderAlert = false
    @State private var folderToDelete: KeyFolder?

    var body: some View {
        NavigationStack {
            ZStack {
                ZStack {
                    Color.keyBackground
                    LinearGradient(
                        colors: [Color.keyActive.opacity(0.06), Color.clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                    RadialGradient(
                        colors: [Color.keyWarning.opacity(0.04), Color.clear],
                        center: .bottomTrailing,
                        startRadius: 0,
                        endRadius: 400
                    )
                }
                .ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        vaultHero
                        searchField
                            .padding(.horizontal, 20)
                            .padding(.top, 20)
                        sortSection
                            .padding(.top, 20)
                        folderSection
                        filterSection
                        keysContent
                    }
                    .padding(.bottom, 24)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.keyBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            selectedKey = nil
                            selectedProduct = nil
                            showAddKey = true
                        } label: {
                            Label("Add Key", systemImage: "key.fill")
                        }
                        Button {
                            showAddProduct = true
                        } label: {
                            Label("Add Product", systemImage: "folder.badge.plus")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(Color.keyActive)
                            .symbolRenderingMode(.hierarchical)
                    }
                }
            }
            .sheet(isPresented: $showAddKey) {
                AddKeyView(existingKey: selectedKey) {
                    showAddKey = false
                    selectedKey = nil
                }
            }
            .sheet(isPresented: $showAddProduct) {
                AddProductView {
                    showAddProduct = false
                }
            }
            .navigationDestination(item: $selectedKey) { key in
                KeyDetailView(key: key, product: key.productId.flatMap { storage.product(by: $0) }, onTagTap: { tag in
                    viewModel.selectedTag = tag
                    viewModel.selectedFilter = .all
                })
            }
            .navigationDestination(item: $selectedProduct) { product in
                ProductDetailView(product: product)
            }
            .alert("Delete Key", isPresented: .init(get: { keyToDelete != nil }, set: { if !$0 { keyToDelete = nil } })) {
                Button("Cancel", role: .cancel) { keyToDelete = nil }
                Button("Delete", role: .destructive) {
                    if let k = keyToDelete { viewModel.delete(k) }
                    keyToDelete = nil
                }
            } message: {
                Text("Are you sure you want to delete this key?")
            }
            .alert("New Folder", isPresented: $showNewFolderAlert) {
                TextField("Folder name", text: $newFolderName)
                Button("Cancel", role: .cancel) {
                    newFolderName = ""
                }
                Button("Add") {
                    let name = newFolderName.trimmingCharacters(in: .whitespaces)
                    if !name.isEmpty {
                        storage.addFolder(KeyFolder(name: name))
                        newFolderName = ""
                    }
                }
            } message: {
                Text("Enter a name for the new folder.")
            }
            .alert("Delete Folder", isPresented: .init(get: { folderToDelete != nil }, set: { if !$0 { folderToDelete = nil } })) {
                Button("Cancel", role: .cancel) { folderToDelete = nil }
                Button("Delete", role: .destructive) {
                    if let f = folderToDelete {
                        storage.deleteFolder(f)
                        if viewModel.selectedFolderId == f.id { viewModel.selectedFolderId = nil }
                    }
                    folderToDelete = nil
                }
            } message: {
                Text("Keys in this folder will become uncategorized.")
            }
            .alert("Delete Product", isPresented: .init(get: { productToDelete != nil }, set: { if !$0 { productToDelete = nil } })) {
                Button("Cancel", role: .cancel) { productToDelete = nil }
                Button("Delete", role: .destructive) {
                    if let p = productToDelete { viewModel.deleteProduct(p) }
                    productToDelete = nil
                    selectedProduct = nil
                }
            } message: {
                Text("All keys for this product will be deleted.")
            }
        }
    }

    private var vaultHero: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [Color.keyActive.opacity(0.2), Color.keyActive.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 88)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.keyActive.opacity(0.5), Color.keyActive.opacity(0.15)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: Color.keyActive.opacity(0.2), radius: 16, x: 0, y: 6)
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Color.keyActive.opacity(0.25))
                            .frame(width: 52, height: 52)
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.keyActive, Color.keyActive.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Vault")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        HStack(spacing: 6) {
                            Text("\(viewModel.activeCount)")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.keyWarning)
                            Text("active keys")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.7))
                            if let tag = viewModel.selectedTag {
                                Button {
                                    viewModel.clearTagFilter()
                                } label: {
                                    HStack(spacing: 4) {
                                        Text("· \(tag)")
                                            .font(.caption)
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.caption2)
                                    }
                                    .foregroundStyle(Color.keyActive)
                                }
                            }
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
        }
    }

    private var searchField: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.keyActive.opacity(0.2))
                    .frame(width: 36, height: 36)
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.keyActive)
            }
            TextField("Search products or keys...", text: $viewModel.searchText)
                .font(.subheadline)
                .foregroundStyle(.white)
                .tint(Color.keyActive)
                .autocorrectionDisabled()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.06))
                LinearGradient(
                    colors: [Color.keyActive.opacity(0.1), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        )
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.keyActive.opacity(0.2), lineWidth: 1))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 2)
    }

    private var sortSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("SORT BY")
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.2)
                .foregroundStyle(.white.opacity(0.5))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(KeySortOption.allCases, id: \.self) { opt in
                        Button {
                            viewModel.selectedSort = opt
                        } label: {
                            Text(opt.rawValue)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(viewModel.selectedSort == opt ? .white : .white.opacity(0.7))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(
                                    viewModel.selectedSort == opt
                                    ? LinearGradient(colors: [Color.keyActive, Color.keyActive.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                    : LinearGradient(colors: [Color.white.opacity(0.08), Color.white.opacity(0.04)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(viewModel.selectedSort == opt ? Color.keyActive.opacity(0.6) : Color.white.opacity(0.1), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private var folderSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("FOLDERS")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.5))
                Spacer()
                Button {
                    newFolderName = ""
                    showNewFolderAlert = true
                } label: {
                    Image(systemName: "folder.badge.plus")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.keyActive)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: "All", isSelected: viewModel.selectedFolderId == nil, accent: .active) {
                        viewModel.selectedFolderId = nil
                    }
                    ForEach(viewModel.folders) { folder in
                        FilterChip(title: folder.name, isSelected: viewModel.selectedFolderId == folder.id, accent: .active, outline: true) {
                            viewModel.selectedFolderId = folder.id
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                folderToDelete = folder
                            } label: {
                                Label("Delete Folder", systemImage: "trash")
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private var filterSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("FILTER")
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.2)
                .foregroundStyle(.white.opacity(0.5))
                .padding(.horizontal, 20)
                .padding(.top, 12)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(title: "All", isSelected: viewModel.selectedFilter == .all, accent: .active) {
                        viewModel.selectedFilter = .all
                    }
                    FilterChip(title: "Active", isSelected: viewModel.selectedFilter == .active, accent: .active, outline: true) {
                        viewModel.selectedFilter = .active
                    }
                    FilterChip(title: "Expiring", isSelected: viewModel.selectedFilter == .expiringSoon, accent: .warning, outline: true) {
                        viewModel.selectedFilter = .expiringSoon
                    }
                    FilterChip(title: "Expired", isSelected: viewModel.selectedFilter == .expired, accent: .muted, outline: true) {
                        viewModel.selectedFilter = .expired
                    }
                    FilterChip(title: "★ Favorites", isSelected: viewModel.selectedFilter == .favorites, accent: .warning) {
                        viewModel.selectedFilter = .favorites
                    }
                    FilterChip(title: "Archived", isSelected: viewModel.selectedFilter == .archived, accent: .muted, outline: true) {
                        viewModel.selectedFilter = .archived
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private var keysContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("KEYS & PRODUCTS")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.5))
                Spacer()
                Text("\(viewModel.vaultItems.count) items")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)

            if viewModel.vaultItems.isEmpty {
                vaultEmptyState
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
            } else {
                keysList
            }
        }
    }

    private var vaultEmptyState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.keyActive.opacity(0.1))
                    .frame(width: 80, height: 80)
                Image(systemName: "key.radiowaves.forward.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.keyActive, Color.keyActive.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            Text("Your vault is empty")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
            Text("Add a key or create a product to get started")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
            Button {
                showAddKey = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                    Text("Add first key")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.keyBackground)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [Color.keyActive, Color.keyActive.opacity(0.85)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(14)
                .shadow(color: Color.keyActive.opacity(0.4), radius: 10, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }

    private var keysList: some View {
        LazyVStack(spacing: 12) {
            ForEach(viewModel.vaultItems) { item in
                switch item {
                case .product(let product, let keys):
                    ProductCardView(
                        product: product,
                        keysCount: keys.count,
                        folderName: product.folderId.flatMap { storage.folder(by: $0)?.name }
                    )
                    .onTapGesture {
                        selectedProduct = product
                        selectedKey = nil
                    }
                    .contextMenu {
                        Button {
                            viewModel.toggleProductFavorite(product)
                        } label: {
                            Label(product.isFavorite ? "Remove from Favorites" : "Add to Favorites", systemImage: "star.fill")
                        }
                        if product.isArchived {
                            Button {
                                viewModel.unarchiveProduct(product)
                            } label: {
                                Label("Restore", systemImage: "arrow.uturn.backward")
                            }
                        } else {
                            Button {
                                viewModel.archiveProduct(product)
                            } label: {
                                Label("Archive", systemImage: "archivebox")
                            }
                        }
                        Button(role: .destructive) {
                            productToDelete = product
                        } label: {
                            Label("Delete Product", systemImage: "trash")
                        }
                    }
                case .standalone(let key):
                    KeyCardView(
                        key: key,
                        folderName: key.folderId.flatMap { storage.folder(by: $0)?.name },
                        onTagTap: { tag in
                            viewModel.selectedTag = tag
                            viewModel.selectedFilter = .all
                        }
                    )
                    .onTapGesture {
                        selectedKey = key
                        selectedProduct = nil
                    }
                    .contextMenu {
                        Button {
                            viewModel.toggleFavorite(key)
                        } label: {
                            Label(key.isFavorite ? "Remove from Favorites" : "Add to Favorites", systemImage: "star.fill")
                        }
                        Button {
                            _ = viewModel.duplicate(key)
                        } label: {
                            Label("Duplicate", systemImage: "doc.on.doc")
                        }
                        if key.isArchived {
                            Button {
                                viewModel.unarchive(key)
                            } label: {
                                Label("Restore", systemImage: "arrow.uturn.backward")
                            }
                        } else {
                            Button {
                                viewModel.archive(key)
                            } label: {
                                Label("Archive", systemImage: "archivebox")
                            }
                        }
                        Button(role: .destructive) {
                            keyToDelete = key
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .onLongPressGesture {
                        viewModel.toggleFavorite(key)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }
}

private enum ChipAccent {
    case active, warning, muted
}

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    var accent: ChipAccent = .active
    var outline: Bool = false
    let action: () -> Void

    private var borderColor: Color {
        switch accent {
        case .active: return Color.keyActive
        case .warning: return Color.keyWarning
        case .muted: return Color.white.opacity(0.3)
        }
    }

    private var textColor: Color {
        switch accent {
        case .active: return isSelected ? .white : Color.keyActive
        case .warning: return Color.keyWarning
        case .muted: return Color.white.opacity(0.5)
        }
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isSelected && !outline ? .white : textColor)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    Group {
                        if isSelected && !outline {
                            if accent == .warning {
                                LinearGradient(
                                    colors: [Color.keyWarning, Color.keyWarning.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            } else {
                                LinearGradient(
                                    colors: [Color.keyActive, Color.keyActive.opacity(0.75)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            }
                        } else {
                            Color.clear
                        }
                    }
                )
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(borderColor, lineWidth: outline || isSelected ? 1.5 : 0))
                .cornerRadius(14)
                .shadow(color: isSelected && !outline ? borderColor.opacity(0.35) : .clear, radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

private struct ProductCardView: View {
    let product: Product
    let keysCount: Int
    var folderName: String?

    private var borderColor: Color {
        Color.keyActive
    }

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        LinearGradient(
                            colors: [borderColor.opacity(0.25), borderColor.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)
                ProductImageView(product: product, size: 32)
            }
            VStack(alignment: .leading, spacing: 6) {
                if let name = folderName {
                    Text(name.uppercased())
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(0.8)
                        .foregroundStyle(Color.keyActive.opacity(0.9))
                }
                Text(product.name)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                HStack(spacing: 8) {
                    Text("\(keysCount) key\(keysCount == 1 ? "" : "s")")
                        .font(.system(size: 13))
                        .foregroundStyle(borderColor)
                    if product.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(Color.keyWarning)
                    }
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(borderColor.opacity(0.7))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.04))
                LinearGradient(
                    colors: [borderColor.opacity(0.12), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .clipShape(RoundedRectangle(cornerRadius: 18))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    LinearGradient(
                        colors: [borderColor.opacity(0.5), borderColor.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .cornerRadius(18)
        .shadow(color: borderColor.opacity(0.25), radius: 12, x: 0, y: 6)
        .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
    }
}

private struct KeyCardView: View {
    let key: LicenseKey
    var folderName: String?
    var onTagTap: ((String) -> Void)?

    private var borderColor: Color {
        switch key.status {
        case .active: return Color.keyActive
        case .expiringSoon: return Color.keyWarning
        case .expired, .revoked: return Color.white.opacity(0.3)
        }
    }

    private var shadowColor: Color {
        switch key.status {
        case .active: return Color.keyActive
        case .expiringSoon: return Color.keyWarning
        default: return Color.white.opacity(0.2)
        }
    }

    private var daysText: String {
        if let days = key.daysUntilExpiry {
            if days < 0 { return "Expired" }
            if days == 0 { return "Today" }
            return "\(days) d"
        }
        return "∞"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            LinearGradient(
                                colors: [borderColor.opacity(0.25), borderColor.opacity(0.08)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)
                    Image(systemName: key.productIcon)
                        .font(.system(size: 22))
                        .foregroundStyle(borderColor)
                }
                VStack(alignment: .leading, spacing: 4) {
                    if let name = folderName {
                        Text(name.uppercased())
                            .font(.system(size: 10, weight: .semibold))
                            .tracking(0.8)
                            .foregroundStyle(Color.keyActive.opacity(0.9))
                    }
                    Text(key.productName)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(key.licenseType.rawValue)
                        .font(.system(size: 12))
                        .foregroundStyle(borderColor)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    if key.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.keyWarning)
                    }
                    Text(daysText)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(key.status == .expiringSoon ? Color.keyWarning : (key.status == .active ? Color.keyActive : Color.white.opacity(0.5)))
                }
            }
            Text(maskedKey(key.licenseKey))
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(.white.opacity(0.5))
            if !key.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(key.tags, id: \.self) { tag in
                            Button {
                                onTagTap?(tag)
                            } label: {
                                Text(tag)
                                    .font(.system(size: 11))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(borderColor.opacity(0.2))
                                    .foregroundStyle(borderColor)
                                    .cornerRadius(8)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            HStack {
                Text("\(key.usedSeats)/\(key.totalSeats) seats")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.6))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(borderColor.opacity(0.6))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.04))
                LinearGradient(
                    colors: [borderColor.opacity(0.1), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .clipShape(RoundedRectangle(cornerRadius: 18))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    LinearGradient(
                        colors: [borderColor.opacity(0.6), borderColor.opacity(0.25)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .cornerRadius(18)
        .shadow(color: shadowColor.opacity(0.3), radius: 12, x: 0, y: 6)
        .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
    }

    private func maskedKey(_ k: String) -> String {
        guard !k.isEmpty else { return "XXXX-XXXX-XXXX" }
        let parts = k.split(separator: "-", omittingEmptySubsequences: false)
        if parts.count >= 3 {
            return parts.enumerated().map { i, p in
                String(p).count >= 4 ? "XXXX" : String(p)
            }.joined(separator: "-")
        }
        return String(k.prefix(4)) + "-XXXX-XXXX"
    }
}

#Preview {
    KeyVaultView()
}
