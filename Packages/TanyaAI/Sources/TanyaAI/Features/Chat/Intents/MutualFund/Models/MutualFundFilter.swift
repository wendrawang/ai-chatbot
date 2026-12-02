//
//  MutualFundFilter.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Filter daftar produk: mata uang (satu, nil = semua) dari field di samping jenis reksa dana, dan manajer investasi
/// (boleh banyak, kosong = semua) dari panel "Urutkan dan filter".
struct MutualFundFilter: Equatable {
    private(set) var currency: String?
    private(set) var managers: [String] = []

    func matches(_ product: MutualFundProduct) -> Bool {
        let isManagerAllowed = managers.isEmpty || managers.contains(product.manager)
        let isCurrencyAllowed = currency.map { $0 == product.currency } ?? true
        return isManagerAllowed && isCurrencyAllowed
    }

    mutating func toggleManager(_ manager: String) {
        guard managers.contains(manager) else { return managers.append(manager) }
        managers = managers.filter { $0 != manager }
    }

    mutating func selectCurrency(_ currency: String?) {
        self.currency = currency
    }
}
