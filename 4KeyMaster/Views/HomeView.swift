//
//  HomeView.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import SwiftUI

struct HomeView: View {
    @Binding var selectedTab: Int
    @StateObject private var storage = KeysStorage.shared

    private var totalKeys: Int {
        storage.keys.count
    }

    private var activeCount: Int {
        storage.keys.filter { !$0.isArchived && $0.status == .active }.count
    }

    private var expiringCount: Int {
        storage.keys.filter { !$0.isArchived && $0.status == .expiringSoon }.count
    }

    var body: some View {
        ZStack {
            backgroundGradient
                .ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    header
                    statsRow
                    shortcutCards
                }
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 40)
            }
        }
    }

    private var backgroundGradient: some View {
        ZStack {
            Color.keyBackground
            RadialGradient(
                colors: [
                    Color.keyActive.opacity(0.12),
                    Color.keyActive.opacity(0.04),
                    Color.clear
                ],
                center: .topLeading,
                startRadius: 0,
                endRadius: 400
            )
            RadialGradient(
                colors: [
                    Color.keyWarning.opacity(0.06),
                    Color.clear
                ],
                center: .bottomTrailing,
                startRadius: 0,
                endRadius: 350
            )
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            ZStack {
                Image(systemName: "key.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.keyActive, Color.keyActive.opacity(0.6), Color.keyActive.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.keyActive.opacity(0.6), radius: 24, x: 0, y: 0)
                    .shadow(color: Color.keyActive.opacity(0.3), radius: 12, x: 0, y: 4)
            }
            .frame(height: 80)

            Text("KeyMaster")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text(totalKeys == 0 ? "Add your first key" : "Your license vault")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.6))
        }
        .padding(.vertical, 20)
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatPill(value: "\(totalKeys)", label: "Keys", color: .white)
            StatPill(value: "\(activeCount)", label: "Active", color: Color.keyActive)
            StatPill(value: "\(expiringCount)", label: "Expiring", color: Color.keyWarning)
        }
    }

    private var shortcutCards: some View {
        VStack(spacing: 16) {
            ShortcutCard(
                icon: "key.fill",
                title: "Vault",
                subtitle: "All keys & products",
                accent: Color.keyActive
            ) {
                selectedTab = 1
            }

            ShortcutCard(
                icon: "clock.badge.exclamationmark",
                title: "Expiring Soon",
                subtitle: expiringCount > 0 ? "\(expiringCount) need attention" : "All clear",
                accent: Color.keyWarning
            ) {
                selectedTab = 2
            }

            ShortcutCard(
                icon: "chart.pie.fill",
                title: "Analytics",
                subtitle: "Stats & insights",
                accent: Color.keyActive
            ) {
                selectedTab = 3
            }
        }
    }
}

private struct StatPill: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            ZStack {
                LinearGradient(
                    colors: [Color.white.opacity(0.12), Color.white.opacity(0.04)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                RoundedRectangle(cornerRadius: 16)
                    .fill(color.opacity(0.06))
            }
        )
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(
                        colors: [color.opacity(0.5), color.opacity(0.15)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .shadow(color: color.opacity(0.2), radius: 12, x: 0, y: 6)
        .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
    }
}

private struct ShortcutCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let accent: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(0.35), accent.opacity(0.15)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 56, height: 56)
                        .shadow(color: accent.opacity(0.3), radius: 8, x: 0, y: 2)
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundStyle(accent)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(accent.opacity(0.8))
            }
            .padding(20)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.06))
                    LinearGradient(
                        colors: [accent.opacity(0.08), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
            )
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: [accent.opacity(0.4), accent.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: accent.opacity(0.25), radius: 16, x: 0, y: 6)
            .shadow(color: Color.black.opacity(0.25), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HomeView(selectedTab: .constant(0))
}
