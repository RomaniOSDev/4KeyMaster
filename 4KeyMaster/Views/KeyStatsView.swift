//
//  KeyStatsView.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import SwiftUI

struct KeyStatsView: View {
    @StateObject private var viewModel = KeyStatsViewModel()
    @State private var selectedMonth: Date = Date()

    private let calendar = Calendar.current
    private var monthDates: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: selectedMonth),
              let start = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedMonth)) else { return [] }
        let days = range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: start) }
        let firstWeekday = calendar.component(.weekday, from: start) - 1
        return Array(repeating: nil as Date?, count: firstWeekday) + days.map { $0 as Date? }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ZStack {
                    Color.keyBackground
                    LinearGradient(
                        colors: [Color.keyActive.opacity(0.06), Color.clear],
                        startPoint: .topLeading,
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
                        Text("Analytics")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(Color.keyActive)
                        kpiCards
                        expiryCalendar
                        typeChart
                        topProducts
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.keyBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private var kpiCards: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            KPICard(value: "\(viewModel.totalCount)", label: "Total keys", color: .white)
            KPICard(value: "\(viewModel.activeCount)", label: "Active", color: Color.keyActive)
            KPICard(value: "\(viewModel.expiringSoonCount)", label: "Expiring soon", color: Color.keyWarning)
            KPICard(value: "\(viewModel.expiredCount)", label: "Expired", color: Color.white.opacity(0.5))
        }
    }

    private var expiryCalendar: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Expirations")
                .font(.headline)
                .foregroundStyle(Color.keyActive)
            HStack {
                Button {
                    if let prev = calendar.date(byAdding: .month, value: -1, to: selectedMonth) {
                        selectedMonth = prev
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(Color.keyActive)
                }
                Spacer()
                Text(selectedMonth.formatted(.dateTime.month(.wide).year()))
                    .foregroundStyle(.white)
                Spacer()
                Button {
                    if let next = calendar.date(byAdding: .month, value: 1, to: selectedMonth) {
                        selectedMonth = next
                    }
                } label: {
                    Image(systemName: "chevron.right")
                        .foregroundStyle(Color.keyActive)
                }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(Array(["S", "M", "T", "W", "T", "F", "S"].enumerated()), id: \.offset) { _, d in
                    Text(d)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.5))
                }
                ForEach(Array(monthDates.enumerated()), id: \.offset) { _, date in
                    if let d = date {
                        DayCell(date: d, calendar: calendar, keys: viewModel.keysExpiring(on: d))
                    } else {
                        Color.clear.frame(width: 32, height: 32)
                    }
                }
            }
        }
        .padding(16)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.06))
                LinearGradient(
                    colors: [Color.keyActive.opacity(0.08), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        )
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.keyActive.opacity(0.2), lineWidth: 1))
        .cornerRadius(16)
        .shadow(color: Color.keyActive.opacity(0.15), radius: 10, x: 0, y: 4)
        .shadow(color: Color.black.opacity(0.15), radius: 4, x: 0, y: 2)
    }

    private var typeChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("By type")
                .font(.headline)
                .foregroundStyle(Color.keyActive)
            if viewModel.typeDistribution.isEmpty {
                Text("No data")
                    .foregroundStyle(.white.opacity(0.5))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
            } else {
                let total = viewModel.typeDistribution.reduce(0) { $0 + $1.1 }
                HStack(spacing: 0) {
                    ForEach(Array(viewModel.typeDistribution.enumerated()), id: \.offset) { i, item in
                        let pct = total > 0 ? CGFloat(item.1) / CGFloat(total) : 0
                        Rectangle()
                            .fill(segmentColor(i))
                            .frame(width: pct > 0 ? nil : 0)
                            .layoutPriority(pct)
                    }
                }
                .frame(height: 24)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                HStack(spacing: 16) {
                    ForEach(Array(viewModel.typeDistribution.enumerated()), id: \.offset) { i, item in
                        HStack(spacing: 6) {
                            Circle()
                                .fill(segmentColor(i))
                                .frame(width: 8, height: 8)
                            Text("\(item.0.rawValue): \(item.1)")
                                .font(.caption)
                                .foregroundStyle(.white)
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.06))
                LinearGradient(
                    colors: [Color.keyWarning.opacity(0.06), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        )
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.keyWarning.opacity(0.2), lineWidth: 1))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 3)
    }

    private func segmentColor(_ index: Int) -> Color {
        switch index % 3 {
        case 0: return Color.keyActive
        case 1: return Color.keyWarning
        default: return Color.white.opacity(0.3)
        }
    }

    private var topProducts: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top used keys")
                .font(.headline)
                .foregroundStyle(Color.keyActive)
            let top = viewModel.topUsedKeys()
            if top.isEmpty {
                Text("No keys yet")
                    .foregroundStyle(.white.opacity(0.5))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            } else {
                ForEach(top) { key in
                    HStack {
                        Image(systemName: key.productIcon)
                            .foregroundStyle(Color.keyActive)
                            .frame(width: 24)
                        Text(key.productName)
                            .foregroundStyle(.white)
                        Spacer()
                        Text("\(key.usedSeats)/\(key.totalSeats)")
                            .foregroundStyle(Color.keyActive)
                            .font(.caption)
                    }
                    .padding(.vertical, 6)
                }
            }
        }
        .padding(16)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.06))
                LinearGradient(
                    colors: [Color.keyActive.opacity(0.06), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        )
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.keyActive.opacity(0.2), lineWidth: 1))
        .cornerRadius(16)
        .shadow(color: Color.keyActive.opacity(0.12), radius: 8, x: 0, y: 3)
        .shadow(color: Color.black.opacity(0.12), radius: 4, x: 0, y: 2)
    }
}

private struct DayCell: View {
    let date: Date
    let calendar: Calendar
    let keys: [LicenseKey]

    private var markerColor: Color? {
        guard !keys.isEmpty else { return nil }
        if keys.contains(where: { $0.status == .expired }) { return Color.white.opacity(0.3) }
        if keys.contains(where: { $0.status == .expiringSoon }) { return Color.keyWarning }
        return Color.keyActive
    }

    var body: some View {
        Text("\(calendar.component(.day, from: date))")
            .font(.caption2)
            .foregroundStyle(.white)
            .frame(width: 32, height: 32)
            .background(markerColor?.opacity(0.3) ?? Color.clear)
            .clipShape(Circle())
            .overlay(Circle().stroke(markerColor ?? .clear, lineWidth: markerColor != nil ? 1.5 : 0))
    }
}

private struct KPICard: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(color)
            Text(label)
                .font(.caption)
                .foregroundStyle(Color.keyActive)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.06))
                LinearGradient(
                    colors: [color.opacity(0.15), color.opacity(0.03)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
        .cornerRadius(16)
        .shadow(color: color.opacity(0.2), radius: 10, x: 0, y: 4)
        .shadow(color: Color.black.opacity(0.15), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    KeyStatsView()
}
