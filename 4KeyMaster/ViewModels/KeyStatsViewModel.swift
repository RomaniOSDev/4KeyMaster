//
//  KeyStatsViewModel.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import Foundation
import Combine

final class KeyStatsViewModel: ObservableObject {
    @Published var keys: [LicenseKey] = []
    @Published var expiryDates: [Date] = []

    private let storage: KeysStorage
    private var cancellables = Set<AnyCancellable>()

    init(storage: KeysStorage = .shared) {
        self.storage = storage
        storage.$keys
            .receive(on: DispatchQueue.main)
            .sink { [weak self] k in
                let active = k.filter { !$0.isArchived }
                self?.keys = active
                self?.expiryDates = active.compactMap { $0.expiryDate }
            }
            .store(in: &cancellables)
    }

    var totalCount: Int { keys.count }
    var activeCount: Int { keys.filter { $0.status == .active }.count }
    var expiringSoonCount: Int { keys.filter { $0.status == .expiringSoon }.count }
    var expiredCount: Int { keys.filter { $0.status == .expired }.count }

    func keysByType(_ type: LicenseType) -> Int {
        keys.filter { $0.licenseType == type }.count
    }

    var typeDistribution: [(LicenseType, Int)] {
        LicenseType.allCases.map { ($0, keysByType($0)) }.filter { $0.1 > 0 }
    }

    func keysExpiring(on date: Date) -> [LicenseKey] {
        let cal = Calendar.current
        return keys.filter { key in
            guard let exp = key.expiryDate else { return false }
            return cal.isDate(exp, inSameDayAs: date)
        }
    }

    func topUsedKeys(limit: Int = 5) -> [LicenseKey] {
        keys.sorted { $0.usedSeats > $1.usedSeats }.prefix(limit).map { $0 }
    }
}
