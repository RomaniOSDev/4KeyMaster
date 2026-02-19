//
//  KeyDetailView.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import SwiftUI

struct KeyDetailView: View {
    let key: LicenseKey
    var product: Product?
    var onTagTap: ((String) -> Void)?
    @Environment(\.dismiss) private var dismiss
    @State private var showEdit = false
    @State private var showDeleteAlert = false
    @State private var showCopied = false
    @State private var showQR = false
    private let storage = KeysStorage.shared

    private var borderColor: Color {
        switch key.status {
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
                    colors: [Color.keyActive.opacity(0.08), Color.clear],
                    startPoint: .top,
                    endPoint: .center
                )
                RadialGradient(
                    colors: [Color.keyWarning.opacity(0.04), Color.clear],
                    center: .bottomTrailing,
                    startRadius: 0,
                    endRadius: 350
                )
            }
            .ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    if let p = product, let urlString = p.vendorURL, let url = URL(string: urlString) {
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
                                    colors: [Color.keyActive.opacity(0.15), Color.keyActive.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            )
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.keyActive.opacity(0.6), lineWidth: 1.5))
                            .cornerRadius(12)
                            .shadow(color: Color.keyActive.opacity(0.2), radius: 8, x: 0, y: 2)
                        }
                        .buttonStyle(.plain)
                    }
                    keyCard
                    statusBlock
                    detailsBlock
                    if !key.tags.isEmpty { tagsBlock }
                    if !key.notes.isEmpty { notesBlock }
                    actions
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.keyBackground, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toast(isPresented: $showCopied, message: "Copied")
        .sheet(isPresented: $showEdit) {
            AddKeyView(existingKey: key) {
                showEdit = false
                dismiss()
            }
        }
        .sheet(isPresented: $showQR) {
            KeyQRView(key: key)
        }
        .alert("Delete Key", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                storage.delete(key)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete this key?")
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let p = product {
                ProductImageView(product: p, size: 60)
            } else {
                Image(systemName: key.productIcon)
                    .font(.system(size: 60))
                    .foregroundStyle(borderColor)
            }
            Text(product?.name ?? key.productName)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundStyle(.white)
            Text(key.licenseType.rawValue)
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(borderColor.opacity(0.2))
                .foregroundStyle(borderColor)
                .cornerRadius(12)
        }
    }

    private var keyCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("License Key")
                    .font(.caption)
                    .foregroundStyle(Color.keyActive)
                Spacer()
                Button {
                    UIPasteboard.general.string = key.licenseKey
                    let generator = UIImpactFeedbackGenerator(style: .light)
                    generator.impactOccurred()
                    showCopied = true
                } label: {
                    Image(systemName: "doc.on.doc")
                        .foregroundStyle(Color.keyActive)
                }
            }
            Text(key.licenseKey)
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(.white)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.06))
                LinearGradient(
                    colors: [borderColor.opacity(0.12), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        )
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(borderColor.opacity(0.3), lineWidth: 1))
        .cornerRadius(16)
        .shadow(color: borderColor.opacity(0.2), radius: 12, x: 0, y: 4)
        .shadow(color: Color.black.opacity(0.15), radius: 4, x: 0, y: 2)
    }

    private var statusBlock: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(borderColor)
                .frame(width: 10, height: 10)
            Text(key.status.rawValue)
                .foregroundStyle(borderColor)
            if let days = key.daysUntilExpiry {
                Text(days >= 0 ? "\(days) days left" : "Expired")
                    .foregroundStyle(borderColor)
            }
        }
        .font(.subheadline)
    }

    private var detailsBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "calendar")
                    .foregroundStyle(Color.keyActive)
                Text("Purchased: \(key.purchaseDate.formatted(date: .abbreviated, time: .omitted))")
                    .foregroundStyle(.white)
            }
            .font(.subheadline)
            if let exp = key.expiryDate {
                HStack {
                    Image(systemName: "clock")
                        .foregroundStyle(borderColor)
                    Text("Expires: \(exp.formatted(date: .abbreviated, time: .omitted))")
                        .foregroundStyle(borderColor)
                }
                .font(.subheadline)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("\(key.usedSeats)/\(key.totalSeats) used")
                    .font(.caption)
                    .foregroundStyle(.white)
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 8)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(key.usedSeats >= key.totalSeats ? Color.keyWarning : Color.keyActive)
                            .frame(width: key.totalSeats > 0 ? g.size.width * CGFloat(key.usedSeats) / CGFloat(key.totalSeats) : 0, height: 8)
                    }
                }
                .frame(height: 8)
            }
        }
    }

    private var tagsBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Tags")
                .font(.caption)
                .foregroundStyle(Color.keyActive)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(key.tags, id: \.self) { tag in
                        Button {
                            onTagTap?(tag)
                            dismiss()
                        } label: {
                            Text(tag)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.keyActive.opacity(0.1))
                                .foregroundStyle(Color.keyActive)
                                .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var notesBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes")
                .font(.caption)
                .foregroundStyle(Color.keyActive)
            Text(key.notes)
                .foregroundStyle(.white)
                .font(.body)
        }
    }

    private var actions: some View {
        VStack(spacing: 12) {
            Button {
                showEdit = true
            } label: {
                Text("Edit")
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.keyBackground)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [Color.keyActive, Color.keyActive.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(12)
                    .shadow(color: Color.keyActive.opacity(0.4), radius: 10, x: 0, y: 4)
                    .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
            }
            .buttonStyle(.plain)
            Button {
                showQR = true
            } label: {
                HStack {
                    Image(systemName: "qrcode")
                    Text("Show QR Code")
                }
                .foregroundStyle(Color.keyActive)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(
                        colors: [Color.keyActive.opacity(0.12), Color.keyActive.opacity(0.04)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                )
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.keyActive.opacity(0.6), lineWidth: 1.5))
                .cornerRadius(12)
                .shadow(color: Color.keyActive.opacity(0.15), radius: 6, x: 0, y: 2)
            }
            .buttonStyle(.plain)
            Button {
                shareKey()
            } label: {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Share Key")
                }
                .foregroundStyle(Color.keyActive)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.keyActive, lineWidth: 1))
            }
            .buttonStyle(.plain)
            Button {
                _ = storage.duplicate(key)
                dismiss()
            } label: {
                HStack {
                    Image(systemName: "doc.on.doc")
                    Text("Duplicate Key")
                }
                .foregroundStyle(Color.keyActive)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.keyActive, lineWidth: 1))
            }
            .buttonStyle(.plain)
            if key.isArchived {
                Button {
                    storage.unarchive(key)
                    dismiss()
                } label: {
                    Text("Restore from Archive")
                        .foregroundStyle(Color.keyWarning)
                }
            } else {
                Button {
                    storage.archive(key)
                    dismiss()
                } label: {
                    Text("Archive")
                        .foregroundStyle(Color.keyWarning)
                }
            }
            Button("Delete") {
                showDeleteAlert = true
            }
            .foregroundStyle(Color.keyWarning)
        }
    }

    private func shareKey() {
        let av = UIActivityViewController(activityItems: [key.licenseKey], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = windowScene.windows.first?.rootViewController {
            root.present(av, animated: true)
        }
    }
}

#Preview {
    NavigationStack {
        KeyDetailView(key: LicenseKey(
            productName: "Adobe Photoshop",
            productIcon: "paintbrush.fill",
            licenseKey: "XXXX-XXXX-XXXX-XXXX",
            licenseType: .subscription,
            expiryDate: Date().addingTimeInterval(86400 * 14)
        ))
    }
}
