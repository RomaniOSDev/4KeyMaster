//
//  OnboardingView.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "key.fill",
            title: "Keep Keys Safe",
            subtitle: "Store all your license keys, serials and subscriptions in one secure place."
        ),
        OnboardingPage(
            icon: "folder.fill.badge.plus",
            title: "Organize by Product",
            subtitle: "Group keys by app or service. Find what you need in seconds."
        ),
        OnboardingPage(
            icon: "clock.badge.checkmark",
            title: "Never Miss Expiry",
            subtitle: "See what’s expiring soon and renew in time."
        )
    ]

    var body: some View {
        ZStack {
            backgroundGradient
                .ignoresSafeArea()
            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        onboardingPageView(page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.25), value: currentPage)

                pageIndicator
                primaryButton
            }
        }
        .preferredColorScheme(.dark)
    }

    private func onboardingPageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: 32) {
            Spacer()
            Image(systemName: page.icon)
                .font(.system(size: 72))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.keyActive, Color.keyActive.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color.keyActive.opacity(0.4), radius: 24, x: 0, y: 0)
            VStack(spacing: 12) {
                Text(page.title)
                    .font(.title.bold())
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                Text(page.subtitle)
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            Spacer()
            Spacer()
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<pages.count, id: \.self) { index in
                Capsule()
                    .fill(index == currentPage ? Color.keyActive : Color.white.opacity(0.3))
                    .frame(width: index == currentPage ? 24 : 8, height: 8)
                    .animation(.easeInOut(duration: 0.25), value: currentPage)
            }
        }
        .padding(.bottom, 32)
    }

    private var primaryButton: some View {
        Button {
            if currentPage < pages.count - 1 {
                currentPage += 1
            } else {
                completeOnboarding()
            }
        } label: {
            Text(currentPage < pages.count - 1 ? "Continue" : "Get Started")
                .font(.headline.weight(.semibold))
                .foregroundStyle(Color.keyBackground)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [Color.keyActive, Color.keyActive.opacity(0.85)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 24)
        .padding(.bottom, 48)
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
                endRadius: 500
            )
            RadialGradient(
                colors: [
                    Color.keyWarning.opacity(0.06),
                    Color.clear
                ],
                center: .bottomTrailing,
                startRadius: 0,
                endRadius: 400
            )
        }
    }

    private func completeOnboarding() {
        hasCompletedOnboarding = true
    }
}

private struct OnboardingPage {
    let icon: String
    let title: String
    let subtitle: String
}

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}
