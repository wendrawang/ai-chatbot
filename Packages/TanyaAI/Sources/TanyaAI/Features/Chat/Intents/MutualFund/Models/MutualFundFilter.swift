//
//  MutualFundFilter.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Filter daftar produk. Kelompok kosong = semua lolos; dalam satu kelompok cukup salah satu yang cocok.
struct MutualFundFilter: Equatable {
    private(set) var managers: [String] = []
    private(set) var currencies: [String] = []

    func matches(_ product: MutualFundProduct) -> Bool {
        let isManagerAllowed = managers.isEmpty || managers.contains(product.manager)
        let isCurrencyAllowed = currencies.isEmpty || currencies.contains(product.currency)
        return isManagerAllowed && isCurrencyAllowed
    }

    mutating func toggleManager(_ manager: String) {
        managers = Self.toggling(manager, in: managers)
    }

    mutating func toggleCurrency(_ currency: String) {
        currencies = Self.toggling(currency, in: currencies)
    }
}

// MARK: - Helpers

private extension MutualFundFilter {
    static func toggling(_ value: String, in values: [String]) -> [String] {
        guard values.contains(value) else { return values + [value] }
        return values.filter { $0 != value }
    }
}
