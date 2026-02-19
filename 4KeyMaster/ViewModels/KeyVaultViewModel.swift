//
//  KeyVaultViewModel.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import Foundation
import Combine

enum KeyFilter: String, CaseIterable {
    case all = "All"
    case active = "Active"
    case expiringSoon = "Expiring Soon"
    case expired = "Expired"
    case favorites = "Favorites"
    case archived = "Archived"
}

enum KeySortOption: String, CaseIterable {
    case name = "Name"
    case expiryDate = "Expiry"
    case dateAdded = "Added"
    case expiringSoon = "Expiring first"
}

enum VaultItem: Identifiable {
    case product(Product, keys: [LicenseKey])
    case standalone(LicenseKey)

    var id: String {
        switch self {
        case .product(let p, _): return "p-\(p.id.uuidString)"
        case .standalone(let k): return "k-\(k.id.uuidString)"
        }
    }
}

final class KeyVaultViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var selectedFilter: KeyFilter = .all
    @Published var selectedSort: KeySortOption = .dateAdded
    @Published var selectedFolderId: UUID?
    @Published var selectedTag: String?
    @Published var keys: [LicenseKey] = []
    @Published var vaultItems: [VaultItem] = []
    @Published var folders: [KeyFolder] = []

    private let storage: KeysStorage
    private var cancellables = Set<AnyCancellable>()

    init(storage: KeysStorage = .shared) {
        self.storage = storage
        Publishers.CombineLatest4(
            storage.$keys,
            storage.$folders,
            $searchText,
            $selectedFilter
        )
        .combineLatest(Publishers.CombineLatest4(storage.$products, $selectedSort, $selectedFolderId, $selectedTag))
        .receive(on: DispatchQueue.main)
        .sink { [weak self] first, _ in
            let (_, folders, _, _) = first
            self?.folders = folders
            self?.applyFilter()
        }
        .store(in: &cancellables)
        applyFilter()
    }

    func applyFilter() {
        var standaloneList = storage.keys.filter { $0.productId == nil }
        let q = searchText.lowercased()

        if selectedFilter == .archived {
            standaloneList = standaloneList.filter { $0.isArchived }
        } else {
            standaloneList = standaloneList.filter { !$0.isArchived }
            switch selectedFilter {
            case .all: break
            case .active: standaloneList = standaloneList.filter { $0.status == .active }
            case .expiringSoon: standaloneList = standaloneList.filter { $0.status == .expiringSoon }
            case .expired: standaloneList = standaloneList.filter { $0.status == .expired }
            case .favorites: standaloneList = standaloneList.filter { $0.isFavorite }
            case .archived: break
            }
        }
        if let folderId = selectedFolderId {
            standaloneList = standaloneList.filter { $0.folderId == folderId }
        }
        if let tag = selectedTag, !tag.isEmpty {
            standaloneList = standaloneList.filter { $0.tags.contains(where: { $0.caseInsensitiveCompare(tag) == .orderedSame }) }
        }
        if !searchText.isEmpty {
            standaloneList = standaloneList.filter {
                $0.productName.lowercased().contains(q) ||
                $0.licenseKey.lowercased().contains(q) ||
                $0.tags.contains { $0.lowercased().contains(q) } ||
                $0.notes.lowercased().contains(q)
            }
        }

        var productItems: [(Product, [LicenseKey])] = []
        for product in storage.products {
            var productKeys = storage.keys(for: product.id)
            if selectedFilter == .archived {
                productKeys = productKeys.filter { $0.isArchived }
                if !product.isArchived { continue }
            } else {
                if product.isArchived { continue }
                productKeys = productKeys.filter { !$0.isArchived }
                switch selectedFilter {
                case .all: break
                case .active: productKeys = productKeys.filter { $0.status == .active }
                case .expiringSoon: productKeys = productKeys.filter { $0.status == .expiringSoon }
                case .expired: productKeys = productKeys.filter { $0.status == .expired }
                case .favorites: if !product.isFavorite { productKeys = productKeys.filter { $0.isFavorite } }
                case .archived: break
                }
            }
            if let folderId = selectedFolderId, product.folderId != folderId { continue }
            if let tag = selectedTag, !tag.isEmpty {
                productKeys = productKeys.filter { $0.tags.contains(where: { $0.caseInsensitiveCompare(tag) == .orderedSame }) }
            }
            if !searchText.isEmpty {
                let nameMatch = product.name.lowercased().contains(q)
                productKeys = productKeys.filter { key in
                    nameMatch ||
                    key.licenseKey.lowercased().contains(q) ||
                    key.tags.contains { $0.lowercased().contains(q) } ||
                    key.notes.lowercased().contains(q)
                }
            }
            if !productKeys.isEmpty {
                productItems.append((product, productKeys))
            }
        }

        switch selectedSort {
        case .name:
            standaloneList.sort { $0.productName.localizedCaseInsensitiveCompare($1.productName) == .orderedAscending }
            productItems.sort { $0.0.name.localizedCaseInsensitiveCompare($1.0.name) == .orderedAscending }
        case .expiryDate:
            standaloneList.sort { (a, b) in
                let da = a.expiryDate ?? .distantFuture
                let db = b.expiryDate ?? .distantFuture
                return da < db
            }
            productItems.sort { (a, b) in
                let da = a.1.map(\.expiryDate).compactMap { $0 }.min() ?? .distantFuture
                let db = b.1.map(\.expiryDate).compactMap { $0 }.min() ?? .distantFuture
                return da < db
            }
        case .dateAdded:
            standaloneList.sort { $0.creationDate > $1.creationDate }
            productItems.sort { $0.0.creationDate > $1.0.creationDate }
        case .expiringSoon:
            standaloneList.sort { (a, b) in
                let ad = a.daysUntilExpiry ?? .max
                let bd = b.daysUntilExpiry ?? .max
                if ad < 0 && bd < 0 { return a.creationDate > b.creationDate }
                if ad < 0 { return false }
                if bd < 0 { return true }
                return ad < bd
            }
            productItems.sort { (a, b) in
                let ad = a.1.compactMap(\.daysUntilExpiry).min() ?? .max
                let bd = b.1.compactMap(\.daysUntilExpiry).min() ?? .max
                if ad < 0 && bd < 0 { return a.0.creationDate > b.0.creationDate }
                if ad < 0 { return false }
                if bd < 0 { return true }
                return ad < bd
            }
        }

        keys = standaloneList
        var items: [VaultItem] = productItems.map { .product($0.0, keys: $0.1) }
        items += standaloneList.map { .standalone($0) }
        items = sortVaultItems(items)
        vaultItems = items
    }

    private func sortVaultItems(_ items: [VaultItem]) -> [VaultItem] {
        switch selectedSort {
        case .name:
            return items.sorted { itemName($0).localizedCaseInsensitiveCompare(itemName($1)) == .orderedAscending }
        case .dateAdded:
            return items.sorted { itemDate($0) > itemDate($1) }
        case .expiryDate, .expiringSoon:
            return items.sorted { itemExpiry($0) < itemExpiry($1) }
        }
    }

    private func itemName(_ item: VaultItem) -> String {
        switch item {
        case .product(let p, _): return p.name
        case .standalone(let k): return k.productName
        }
    }

    private func itemDate(_ item: VaultItem) -> Date {
        switch item {
        case .product(let p, _): return p.creationDate
        case .standalone(let k): return k.creationDate
        }
    }

    private func itemExpiry(_ item: VaultItem) -> Date {
        switch item {
        case .product(_, let keys):
            return keys.compactMap(\.expiryDate).min() ?? .distantFuture
        case .standalone(let k):
            return k.expiryDate ?? .distantFuture
        }
    }

    var activeCount: Int {
        let keyCount = storage.keys.filter { $0.productId == nil && !$0.isArchived && $0.status == .active }.count
        let productKeyCount = storage.products.filter { !$0.isArchived }.reduce(0) { sum, p in
            sum + storage.keys(for: p.id).filter { !$0.isArchived && $0.status == .active }.count
        }
        return keyCount + productKeyCount
    }

    func clearTagFilter() {
        selectedTag = nil
    }

    func toggleFavorite(_ key: LicenseKey) {
        storage.toggleFavorite(key)
    }

    func delete(_ key: LicenseKey) {
        storage.delete(key)
    }

    func archive(_ key: LicenseKey) {
        storage.archive(key)
    }

    func unarchive(_ key: LicenseKey) {
        storage.unarchive(key)
    }

    func duplicate(_ key: LicenseKey) -> LicenseKey {
        storage.duplicate(key)
    }

    func toggleProductFavorite(_ product: Product) {
        storage.toggleProductFavorite(product)
    }

    func deleteProduct(_ product: Product) {
        storage.deleteProduct(product)
    }

    func archiveProduct(_ product: Product) {
        storage.archiveProduct(product)
    }

    func unarchiveProduct(_ product: Product) {
        storage.unarchiveProduct(product)
    }
}
