//
//  AddKeyViewModel.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import Foundation
import Combine

final class AddKeyViewModel: ObservableObject {
    @Published var productName = ""
    @Published var productIcon = "key.fill"
    @Published var licenseKey = ""
    @Published var licenseType: LicenseType = .perpetual
    @Published var purchaseDate = Date()
    @Published var expiryDate: Date = Calendar.current.date(byAdding: .month, value: 12, to: Date()) ?? Date()
    @Published var hasExpiryDate = true
    @Published var totalSeats = 1
    @Published var usedSeats = 0
    @Published var tagsString = ""
    @Published var notes = ""
    @Published var isKeyVisible = false
    @Published var folderId: UUID?

    var tags: [String] {
        tagsString.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    private let storage: KeysStorage
    private var editingKey: LicenseKey?
    private var addingToProductId: UUID?

    var isEditing: Bool { editingKey != nil }
    var isAddingToProduct: Bool { addingToProductId != nil }

    init(storage: KeysStorage = .shared, editing key: LicenseKey? = nil, productId: UUID? = nil, productName: String? = nil) {
        self.storage = storage
        self.editingKey = key
        self.addingToProductId = productId
        if let k = key {
            self.productName = k.productName
            self.productIcon = k.productIcon
            self.licenseKey = k.licenseKey
            self.licenseType = k.licenseType
            self.purchaseDate = k.purchaseDate
            self.expiryDate = k.expiryDate ?? Calendar.current.date(byAdding: .month, value: 12, to: Date()) ?? Date()
            self.hasExpiryDate = k.expiryDate != nil
            self.totalSeats = k.totalSeats
            self.usedSeats = k.usedSeats
            self.tagsString = k.tags.joined(separator: ", ")
            self.notes = k.notes
            self.folderId = k.folderId
        } else if let pid = productId, let p = storage.product(by: pid) {
            self.productName = productName ?? p.name
            self.productIcon = p.productIcon
            self.folderId = p.folderId
        }
    }

    func save() {
        let expiry: Date? = hasExpiryDate ? expiryDate : nil
        if let existing = editingKey {
            var k = existing
            k.productName = productName
            k.productIcon = productIcon
            k.licenseKey = licenseKey
            k.licenseType = licenseType
            k.purchaseDate = purchaseDate
            k.expiryDate = expiry
            k.totalSeats = totalSeats
            k.usedSeats = usedSeats
            k.notes = notes
            k.tags = tags
            k.folderId = folderId
            storage.update(k)
        } else {
            var name = productName
            var icon = productIcon
            if let pid = addingToProductId, let p = storage.product(by: pid) {
                name = p.name
                icon = p.productIcon
            }
            let key = LicenseKey(
                productName: name,
                productIcon: icon,
                licenseKey: licenseKey,
                licenseType: licenseType,
                purchaseDate: purchaseDate,
                expiryDate: expiry,
                totalSeats: totalSeats,
                usedSeats: usedSeats,
                notes: notes,
                tags: tags,
                folderId: folderId,
                productId: addingToProductId
            )
            storage.add(key)
        }
    }
}
