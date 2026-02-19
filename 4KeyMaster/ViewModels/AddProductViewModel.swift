//
//  AddProductViewModel.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import Foundation
import UIKit
import Combine

final class AddProductViewModel: ObservableObject {
    @Published var productName = ""
    @Published var productIcon = "key.fill"
    @Published var productImage: UIImage?
    @Published var vendorURL = ""
    @Published var folderId: UUID?
    @Published var isFavorite = false

    @Published var firstKeyLicenseKey = ""
    @Published var firstKeyType: LicenseType = .perpetual
    @Published var firstKeyPurchaseDate = Date()
    @Published var firstKeyExpiryDate = Date().addingTimeInterval(86400 * 365) ?? Date()
    @Published var firstKeyHasExpiry = true
    @Published var firstKeyTotalSeats = 1
    @Published var firstKeyUsedSeats = 0
    @Published var firstKeyNotes = ""
    @Published var firstKeyTagsString = ""
    @Published var addFirstKey = true

    var firstKeyTags: [String] {
        firstKeyTagsString.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    private let storage: KeysStorage
    private var editingProduct: Product?

    var isEditing: Bool { editingProduct != nil }

    init(storage: KeysStorage = .shared, editing product: Product? = nil) {
        self.storage = storage
        self.editingProduct = product
        if let p = product {
            productName = p.name
            productIcon = p.productIcon
            vendorURL = p.vendorURL ?? ""
            folderId = p.folderId
            isFavorite = p.isFavorite
            if let path = p.productImagePath {
                productImage = ProductImageStorage.loadImage(path: path)
            }
        }
    }

    func save() {
        if let existing = editingProduct {
            var p = existing
            p.name = productName
            p.productIcon = productIcon
            p.vendorURL = vendorURL.isEmpty ? nil : vendorURL
            p.folderId = folderId
            p.isFavorite = isFavorite
            if let image = productImage {
                if let path = ProductImageStorage.saveImage(image, for: p.id) {
                    p.productImagePath = path
                }
            } else {
                ProductImageStorage.deleteImage(path: p.productImagePath)
                p.productImagePath = nil
            }
            storage.updateProduct(p)
        } else {
            let product = Product(
                name: productName,
                productIcon: productIcon,
                vendorURL: vendorURL.isEmpty ? nil : vendorURL,
                folderId: folderId,
                isFavorite: isFavorite
            )
            if let image = productImage, let path = ProductImageStorage.saveImage(image, for: product.id) {
                var p = product
                p.productImagePath = path
                storage.addProduct(p)
            } else {
                storage.addProduct(product)
            }
            if addFirstKey && !firstKeyLicenseKey.isEmpty {
                let expiry = firstKeyHasExpiry ? firstKeyExpiryDate : nil
                let key = LicenseKey(
                    productName: productName,
                    productIcon: productIcon,
                    licenseKey: firstKeyLicenseKey,
                    licenseType: firstKeyType,
                    purchaseDate: firstKeyPurchaseDate,
                    expiryDate: expiry,
                    totalSeats: firstKeyTotalSeats,
                    usedSeats: firstKeyUsedSeats,
                    notes: firstKeyNotes,
                    tags: firstKeyTags,
                    folderId: folderId,
                    productId: product.id
                )
                storage.add(key)
            }
        }
    }
}
