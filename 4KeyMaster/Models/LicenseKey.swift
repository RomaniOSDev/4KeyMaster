//
//  LicenseKey.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import Foundation

struct KeyFolder: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String

    init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }
}

struct Product: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String
    var productIcon: String
    var productImagePath: String?
    var vendorURL: String?
    var folderId: UUID?
    var isArchived: Bool
    var isFavorite: Bool
    let creationDate: Date

    init(
        id: UUID = UUID(),
        name: String = "",
        productIcon: String = "key.fill",
        productImagePath: String? = nil,
        vendorURL: String? = nil,
        folderId: UUID? = nil,
        isArchived: Bool = false,
        isFavorite: Bool = false,
        creationDate: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.productIcon = productIcon
        self.productImagePath = productImagePath
        self.vendorURL = vendorURL
        self.folderId = folderId
        self.isArchived = isArchived
        self.isFavorite = isFavorite
        self.creationDate = creationDate
    }
}

enum LicenseType: String, CaseIterable, Codable {
    case perpetual = "Perpetual"
    case subscription = "Subscription"
    case trial = "Trial"
    case volume = "Volume"
}

enum LicenseStatus: String, CaseIterable, Codable {
    case active = "Active"
    case expiringSoon = "Expiring Soon"
    case expired = "Expired"
    case revoked = "Revoked"
}

struct LicenseKey: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var productName: String
    var productIcon: String
    var licenseKey: String
    var licenseType: LicenseType
    var purchaseDate: Date
    var expiryDate: Date?
    var totalSeats: Int
    var usedSeats: Int
    var notes: String
    var isFavorite: Bool
    var tags: [String]
    let creationDate: Date
    var folderId: UUID?
    var isArchived: Bool
    var productId: UUID?

    var status: LicenseStatus {
        guard let expiry = expiryDate else { return .active }
        let daysUntilExpiry = Calendar.current.dateComponents([.day], from: Date(), to: expiry).day ?? 0
        if daysUntilExpiry < 0 {
            return .expired
        } else if daysUntilExpiry <= 30 {
            return .expiringSoon
        } else {
            return .active
        }
    }

    var daysUntilExpiry: Int? {
        guard let expiry = expiryDate else { return nil }
        return Calendar.current.dateComponents([.day], from: Date(), to: expiry).day
    }

    init(
        id: UUID = UUID(),
        productName: String = "",
        productIcon: String = "key.fill",
        licenseKey: String = "",
        licenseType: LicenseType = .perpetual,
        purchaseDate: Date = Date(),
        expiryDate: Date? = nil,
        totalSeats: Int = 1,
        usedSeats: Int = 0,
        notes: String = "",
        isFavorite: Bool = false,
        tags: [String] = [],
        creationDate: Date = Date(),
        folderId: UUID? = nil,
        isArchived: Bool = false,
        productId: UUID? = nil
    ) {
        self.id = id
        self.productName = productName
        self.productIcon = productIcon
        self.licenseKey = licenseKey
        self.licenseType = licenseType
        self.purchaseDate = purchaseDate
        self.expiryDate = expiryDate
        self.totalSeats = totalSeats
        self.usedSeats = usedSeats
        self.notes = notes
        self.isFavorite = isFavorite
        self.tags = tags
        self.creationDate = creationDate
        self.folderId = folderId
        self.isArchived = isArchived
        self.productId = productId
    }

    enum CodingKeys: String, CodingKey {
        case id, productName, productIcon, licenseKey, licenseType, purchaseDate, expiryDate
        case totalSeats, usedSeats, notes, isFavorite, tags, creationDate, folderId, isArchived, productId
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        productName = try c.decode(String.self, forKey: .productName)
        productIcon = try c.decode(String.self, forKey: .productIcon)
        licenseKey = try c.decode(String.self, forKey: .licenseKey)
        licenseType = try c.decode(LicenseType.self, forKey: .licenseType)
        purchaseDate = try c.decode(Date.self, forKey: .purchaseDate)
        expiryDate = try c.decodeIfPresent(Date.self, forKey: .expiryDate)
        totalSeats = try c.decode(Int.self, forKey: .totalSeats)
        usedSeats = try c.decode(Int.self, forKey: .usedSeats)
        notes = try c.decode(String.self, forKey: .notes)
        isFavorite = try c.decode(Bool.self, forKey: .isFavorite)
        tags = try c.decode([String].self, forKey: .tags)
        creationDate = try c.decode(Date.self, forKey: .creationDate)
        folderId = try c.decodeIfPresent(UUID.self, forKey: .folderId)
        isArchived = try c.decodeIfPresent(Bool.self, forKey: .isArchived) ?? false
        productId = try c.decodeIfPresent(UUID.self, forKey: .productId)
    }
}
