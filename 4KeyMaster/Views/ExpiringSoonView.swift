//
//  ExpiringSoonView.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import SwiftUI

struct ExpiringSoonView: View {
    @StateObject private var storage = KeysStorage.shared
    @State private var selectedKey: LicenseKey?

    private var expiringKeys: [LicenseKey] {
        storage.keys.filter { !$0.isArchived && $0.status == .expiringSoon }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ZStack {
                    Color.keyBackground
                    LinearGradient(
                        colors: [Color.keyWarning.opacity(0.06), Color.clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                    RadialGradient(
                        colors: [Color.keyActive.opacity(0.05), Color.clear],
                        center: .bottomLeading,
                        startRadius: 0,
                        endRadius: 400
                    )
                }
                .ignoresSafeArea()
                if expiringKeys.isEmpty {
                    emptyState
                } else {
                    keysList
                }
            }
            .navigationTitle("Expiring Soon")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.keyBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .navigationDestination(item: $selectedKey) { key in
                KeyDetailView(key: key)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            ZStack {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.keyActive, Color.keyActive.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.keyActive.opacity(0.5), radius: 20, x: 0, y: 0)
                    .shadow(color: Color.keyActive.opacity(0.25), radius: 8, x: 0, y: 4)
            }
            Text("All keys are fine")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
            Text("No keys expiring in the next 30 days")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var keysList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Keys requiring attention")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.horizontal)
                ForEach(expiringKeys) { key in
                    ExpiringKeyCard(key: key)
                        .onTapGesture { selectedKey = key }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
    }
}

private struct ExpiringKeyCard: View {
    let key: LicenseKey

    private var progress: Double {
        guard let exp = key.expiryDate else { return 0 }
        let total = exp.timeIntervalSince(key.purchaseDate)
        let elapsed = Date().timeIntervalSince(key.purchaseDate)
        guard total > 0 else { return 1 }
        return min(1, max(0, elapsed / total))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(key.productName)
                        .font(.headline)
                        .foregroundStyle(.white)
                    if let days = key.daysUntilExpiry {
                        Text("\(days) days left")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(Color.keyWarning)
                    }
                }
                Spacer()
                Image(systemName: key.productIcon)
                    .font(.title)
                    .foregroundStyle(Color.keyWarning)
            }
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.keyWarning)
                        .frame(width: g.size.width * progress, height: 6)
                }
            }
            .frame(height: 6)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                Color.keyBackground
                LinearGradient(
                    colors: [Color.keyWarning.opacity(0.15), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(
                        colors: [Color.keyWarning.opacity(0.9), Color.keyWarning.opacity(0.4)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
        )
        .cornerRadius(16)
        .shadow(color: Color.keyWarning.opacity(0.35), radius: 12, x: 0, y: 6)
        .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    ExpiringSoonView()
}
