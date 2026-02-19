//
//  ProductImageStorage.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import UIKit

enum ProductImageStorage {
    private static let folderName = "ProductImages"

    static func saveImage(_ image: UIImage, for productId: UUID) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        let fileName = "\(productId.uuidString).jpg"
        let url = documentsURL.appendingPathComponent(folderName)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        let fileURL = url.appendingPathComponent(fileName)
        do {
            try data.write(to: fileURL)
            return "\(folderName)/\(fileName)"
        } catch {
            return nil
        }
    }

    static func loadImage(path: String?) -> UIImage? {
        guard let path = path else { return nil }
        let url = documentsURL.appendingPathComponent(path)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    static func deleteImage(path: String?) {
        guard let path = path else { return }
        let url = documentsURL.appendingPathComponent(path)
        try? FileManager.default.removeItem(at: url)
    }

    private static var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
