//
//  SettingsView.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import SwiftUI
import StoreKit

struct SettingsView: View {
    var body: some View {
        ZStack {
            backgroundGradient
                .ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    header
                    settingsSection
                }
                .padding(.bottom, 40)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var backgroundGradient: some View {
        ZStack {
            Color.keyBackground
            RadialGradient(
                colors: [
                    Color.keyActive.opacity(0.1),
                    Color.keyActive.opacity(0.03),
                    Color.clear
                ],
                center: .topLeading,
                startRadius: 0,
                endRadius: 400
            )
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "gearshape.fill")
                .font(.system(size: 44))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.keyActive, Color.keyActive.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text("Settings")
                .font(.title.bold())
                .foregroundStyle(.white)
        }
        .padding(.top, 28)
        .padding(.bottom, 24)
    }

    private var settingsSection: some View {
        VStack(spacing: 12) {
            SettingsRow(
                icon: "star.fill",
                title: "Rate Us",
                accent: .warning
            ) {
                rateApp()
            }
            SettingsRow(
                icon: "lock.shield.fill",
                title: "Privacy Policy",
                accent: .active
            ) {
                openURL("https://www.termsfeed.com/live/7af9355c-4c7d-4a93-a617-58dbe3fb3369")
            }
            SettingsRow(
                icon: "doc.text.fill",
                title: "Terms of Use",
                accent: .active
            ) {
                openURL("https://www.termsfeed.com/live/8e31d781-8715-47f0-9320-9d8fb47b4a6b")
            }
        }
        .padding(.horizontal, 20)
    }

    private func openURL(_ string: String) {
        if let url = URL(string: string) {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

private struct SettingsRow: View {
    let icon: String
    let title: String
    let accent: RowAccent
    let action: () -> Void

    enum RowAccent {
        case active
        case warning
    }

    private var iconColor: Color {
        switch accent {
        case .active: return Color.keyActive
        case .warning: return Color.keyWarning
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(iconColor)
                    .frame(width: 32, height: 32, alignment: .center)
                Text(title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.5))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.keyActive.opacity(0.2), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsView()
}
