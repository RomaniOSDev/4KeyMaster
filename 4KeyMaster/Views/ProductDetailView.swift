//
//  ProductDetailView.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import SwiftUI

struct ProductDetailView: View {
    let product: Product
    @StateObject private var storage = KeysStorage.shared
    @Environment(\.dismiss) private var dismiss
    @State private var showEditProduct = false
    @State private var showAddKey = false
    @State private var selectedKey: LicenseKey?
    @State private var showDeleteProductAlert = false
    @State private var keyToDelete: LicenseKey?

    private var productKeys: [LicenseKey] {
        storage.keys(for: product.id)
    }

    private var worstStatus: LicenseStatus {
        productKeys.map(\.status).min { s1, s2 in
            let order: [LicenseStatus] = [.expired, .expiringSoon, .active]
            return (order.firstIndex(of: s1) ?? 3) < (order.firstIndex(of: s2) ?? 3)
        } ?? .active
    }

    private var borderColor: Color {
        switch worstStatus {
        case .active: return Color.keyActive
        case .expiringSoon: return Color.keyWarning
        case .expired, .revoked: return Color.white.opacity(0.3)
        }
    }

    var body: some View {
        ZStack {
            ZStack {
                Color.keyBackground
                LinearGradient(
                    colors: [borderColor.opacity(0.08), Color.clear],
                    startPoint: .top,
                    endPoint: .center
                )
            }
            .ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    if let urlString = product.vendorURL, let url = URL(string: urlString) {
                        Link(destination: url) {
                            HStack {
                                Image(systemName: "safari")
                                Text("Vendor / Support")
                            }
                            .foregroundStyle(Color.keyActive)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                LinearGradient(
                                    colors: [Color.keyActive.opacity(0.12), Color.keyActive.opacity(0.04)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            )
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.keyActive.opacity(0.5), lineWidth: 1.5))
                            .cornerRadius(12)
                            .shadow(color: Color.keyActive.opacity(0.2), radius: 8, x: 0, y: 2)
                        }
                        .buttonStyle(.plain)
                    }
                    keysSection
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.keyBackground, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button { showEditProduct = true } label: {
                        Label("Edit Product", systemImage: "pencil")
                    }
                    Button(role: .destructive) { showDeleteProductAlert = true } label: {
                        Label("Delete Product", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundStyle(Color.keyActive)
                }
            }
        }
        .sheet(isPresented: $showEditProduct) {
            AddProductView(existingProduct: product) {
                showEditProduct = false
                dismiss()
            }
        }
        .sheet(isPresented: $showAddKey) {
            AddKeyView(productId: product.id, productName: product.name) {
                showAddKey = false
            }
        }
        .navigationDestination(item: $selectedKey) { key in
            KeyDetailView(key: key, product: storage.product(by: key.productId ?? product.id) ?? product, onTagTap: nil)
        }
        .alert("Delete Product", isPresented: $showDeleteProductAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                storage.deleteProduct(product)
                dismiss()
            }
        } message: {
            Text("All keys for this product will be deleted.")
        }
        .alert("Delete Key", isPresented: .init(get: { keyToDelete != nil }, set: { if !$0 { keyToDelete = nil } })) {
            Button("Cancel", role: .cancel) { keyToDelete = nil }
            Button("Delete", role: .destructive) {
                if let k = keyToDelete { storage.delete(k) }
                keyToDelete = nil
            }
        } message: {
            Text("Are you sure you want to delete this key?")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            ProductImageView(product: product, size: 64)
            Text(product.name)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundStyle(.white)
            if product.isFavorite {
                Image(systemName: "star.fill")
                    .foregroundStyle(Color.keyWarning)
            }
        }
    }

    private var keysSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Keys (\(productKeys.count))")
                    .font(.headline)
                    .foregroundStyle(Color.keyActive)
                Spacer()
                Button {
                    showAddKey = true
                } label: {
                    Label("Add Key", systemImage: "plus.circle.fill")
                        .foregroundStyle(Color.keyActive)
                }
            }
            ForEach(productKeys) { key in
                ProductKeyRowView(key: key, statusColor: borderColor)
                    .onTapGesture { selectedKey = key }
                    .contextMenu {
                        Button { _ = storage.duplicate(key) } label: {
                            Label("Duplicate", systemImage: "doc.on.doc")
                        }
                        Button(role: .destructive) { keyToDelete = key } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            keyToDelete = key
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
    }
}

private struct ProductKeyRowView: View {
    let key: LicenseKey
    let statusColor: Color

    private var daysText: String {
        if let days = key.daysUntilExpiry {
            if days < 0 { return "Expired" }
            if days == 0 { return "Today" }
            return "\(days) d"
        }
        return "∞"
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(maskedKey(key.licenseKey))
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(.white)
                Text(key.licenseType.rawValue)
                    .font(.caption)
                    .foregroundStyle(statusColor)
            }
            Spacer()
            Text(daysText)
                .font(.caption)
                .foregroundStyle(statusColor)
            Text("\(key.usedSeats)/\(key.totalSeats)")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
        }
        .padding(12)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.06))
                LinearGradient(
                    colors: [statusColor.opacity(0.12), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        )
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(statusColor.opacity(0.5), lineWidth: 1))
        .cornerRadius(12)
        .shadow(color: statusColor.opacity(0.2), radius: 8, x: 0, y: 3)
        .shadow(color: Color.black.opacity(0.12), radius: 4, x: 0, y: 2)
    }

    private func maskedKey(_ k: String) -> String {
        guard !k.isEmpty else { return "XXXX-XXXX-XXXX" }
        let parts = k.split(separator: "-", omittingEmptySubsequences: false)
        if parts.count >= 3 {
            return parts.enumerated().map { i, p in String(p).count >= 4 ? "XXXX" : String(p) }.joined(separator: "-")
        }
        return String(k.prefix(4)) + "-XXXX-XXXX"
    }
}

#Preview {
    NavigationStack {
        ProductDetailView(product: Product(name: "Adobe CC", productIcon: "paintbrush.fill"))
    }
}
