//
//  KeysStorage.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import Foundation
import Combine

final class KeysStorage: ObservableObject {
    static let shared = KeysStorage()
    private let keysKey = "keymaster_license_keys"
    private let foldersKey = "keymaster_folders"
    private let productsKey = "keymaster_products"
    private let defaults = UserDefaults.standard

    @Published private(set) var keys: [LicenseKey] = []
    @Published private(set) var folders: [KeyFolder] = []
    @Published private(set) var products: [Product] = []

    private init() {
        load()
    }

    func load() {
        if let data = defaults.data(forKey: keysKey),
           let decoded = try? JSONDecoder().decode([LicenseKey].self, from: data) {
            keys = decoded
        } else {
            keys = []
        }
        if let data = defaults.data(forKey: foldersKey),
           let decoded = try? JSONDecoder().decode([KeyFolder].self, from: data) {
            folders = decoded
        } else {
            folders = []
        }
        if let data = defaults.data(forKey: productsKey),
           let decoded = try? JSONDecoder().decode([Product].self, from: data) {
            products = decoded
        } else {
            products = []
        }
    }

    func saveKeys(_ newKeys: [LicenseKey]) {
        keys = newKeys
        if let data = try? JSONEncoder().encode(keys) {
            defaults.set(data, forKey: keysKey)
        }
    }

    func saveFolders(_ newFolders: [KeyFolder]) {
        folders = newFolders
        if let data = try? JSONEncoder().encode(folders) {
            defaults.set(data, forKey: foldersKey)
        }
    }

    func saveProducts(_ newProducts: [Product]) {
        products = newProducts
        if let data = try? JSONEncoder().encode(products) {
            defaults.set(data, forKey: productsKey)
        }
    }

    func add(_ key: LicenseKey) {
        var k = keys
        k.append(key)
        saveKeys(k)
    }

    func update(_ key: LicenseKey) {
        var k = keys
        if let i = k.firstIndex(where: { $0.id == key.id }) {
            k[i] = key
            saveKeys(k)
        }
    }

    func delete(_ key: LicenseKey) {
        saveKeys(keys.filter { $0.id != key.id })
    }

    func toggleFavorite(_ key: LicenseKey) {
        var k = key
        k.isFavorite.toggle()
        update(k)
    }

    func archive(_ key: LicenseKey) {
        var k = key
        k.isArchived = true
        update(k)
    }

    func unarchive(_ key: LicenseKey) {
        var k = key
        k.isArchived = false
        update(k)
    }

    func duplicate(_ key: LicenseKey) -> LicenseKey {
        var copy = LicenseKey(
            productName: key.productName,
            productIcon: key.productIcon,
            licenseKey: key.licenseKey,
            licenseType: key.licenseType,
            purchaseDate: key.purchaseDate,
            expiryDate: key.expiryDate,
            totalSeats: key.totalSeats,
            usedSeats: key.usedSeats,
            notes: key.notes,
            isFavorite: false,
            tags: key.tags,
            folderId: key.folderId,
            isArchived: false,
            productId: key.productId
        )
        add(copy)
        return copy
    }

    func addFolder(_ folder: KeyFolder) {
        var f = folders
        f.append(folder)
        saveFolders(f)
    }

    func updateFolder(_ folder: KeyFolder) {
        var f = folders
        if let i = f.firstIndex(where: { $0.id == folder.id }) {
            f[i] = folder
            saveFolders(f)
        }
    }

    func deleteFolder(_ folder: KeyFolder) {
        var k = keys
        for i in k.indices where k[i].folderId == folder.id {
            k[i].folderId = nil
        }
        saveKeys(k)
        saveFolders(folders.filter { $0.id != folder.id })
    }

    func folder(by id: UUID) -> KeyFolder? {
        folders.first { $0.id == id }
    }

    func product(by id: UUID) -> Product? {
        products.first { $0.id == id }
    }

    func keys(for productId: UUID) -> [LicenseKey] {
        keys.filter { $0.productId == productId }
    }

    func addProduct(_ product: Product) {
        var p = products
        p.append(product)
        saveProducts(p)
    }

    func updateProduct(_ product: Product) {
        var p = products
        if let i = p.firstIndex(where: { $0.id == product.id }) {
            p[i] = product
            saveProducts(p)
        }
    }

    func deleteProduct(_ product: Product) {
        ProductImageStorage.deleteImage(path: product.productImagePath)
        saveKeys(keys.filter { $0.productId != product.id })
        saveProducts(products.filter { $0.id != product.id })
    }

    func toggleProductFavorite(_ product: Product) {
        var p = product
        p.isFavorite.toggle()
        updateProduct(p)
    }

    func archiveProduct(_ product: Product) {
        var p = product
        p.isArchived = true
        updateProduct(p)
        keys.filter { $0.productId == product.id }.forEach { archive($0) }
    }

    func unarchiveProduct(_ product: Product) {
        var p = product
        p.isArchived = false
        updateProduct(p)
        keys.filter { $0.productId == product.id }.forEach { unarchive($0) }
    }
}
