//
//  MutualFundFlow+Purchase.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Langkah pembelian: sumber dana (daftar diambil saat sheet dibuka), nominal, syarat & ketentuan (diambil saat sheet
/// dibuka), pemeriksaan sebelum PIN, lalu PIN ke host. PIN diteruskan sekali dan tidak disimpan.
extension MutualFundFlow {
    /// Konfirmasi aktif bila rekening dipilih, nominal diisi, syarat & ketentuan disetujui, dan tidak sedang memeriksa.
    var isPurchaseConfirmable: Bool {
        guard let purchase = state.purchase, purchase.isTermsAccepted, !purchase.isPreparing else { return false }
        return request != nil
    }

    /// "Batalkan" di langkah pembelian: kembali ke informasi produk yang sama.
    func backToReview() {
        guard state.outcome == nil else { return }
        update { $0.purchase = nil }
    }

    func loadAccounts() async {
        guard accountOptions?.value == nil else { return }
        accountOptions = .loading
        do {
            accountOptions = .loaded(try await service.accounts())
        } catch {
            accountOptions = .failed
        }
    }

    func selectAccount(_ accountID: String) {
        guard let account = accountOptions?.value?.first(where: { $0.id == accountID }) else { return }
        update { $0.purchase?.account = .loaded(account) }
    }

    func loadTerms() async {
        guard let productID = state.purchase?.product.id, terms?.value == nil else { return }
        terms = .loading
        do {
            let html = try await service.terms(productID: productID)
            guard state.purchase?.product.id == productID else { return }
            terms = .loaded(html)
        } catch {
            terms = .failed
        }
    }

    func acceptTerms() {
        update { $0.purchase?.isTermsAccepted = true }
    }

    /// Pemeriksaan host sebelum PIN. True = sheet PIN boleh dibuka; gagal = host menampilkan error miliknya.
    func prepare() async -> Bool {
        guard isPurchaseConfirmable, let request else { return false }
        update { $0.purchase?.isPreparing = true }
        defer { update { $0.purchase?.isPreparing = false } }
        do {
            try await service.prepare(request)
            return state.purchase != nil && state.outcome == nil
        } catch {
            service.presentError(error)
            return false
        }
    }

    /// PIN ke host. Nil = PIN ditolak (pesan di bawah titik PIN) atau form sudah tidak menunggu PIN. ACK gagal dilempar
    /// ke pemanggil supaya sheet PIN ditutup dulu sebelum host menampilkan error.
    func submit(pin: String) async throws -> MutualFundReceipt? {
        guard TransactionPIN.isValid(pin), state.outcome == nil, let request else { return nil }
        clearPinError()
        do {
            let receipt = try await service.submit(request, pin: pin)
            update {
                $0.outcome = .purchased(receipt)
                $0.purchase = nil
                $0.review = nil
            }
            return receipt
        } catch MutualFundSubmissionError.pinVerification(let message) {
            update { $0.pinError = message ?? String() }
            return nil
        }
    }

    func clearPinError() {
        guard state.pinError != nil else { return }
        update { $0.pinError = nil }
    }

    func presentError(_ error: Error) {
        service.presentError(error)
    }

    func openLink(_ url: URL) {
        service.openLink(url)
    }

    func openTransactionReceipt(successID: String) {
        service.openTransactionReceipt(successID: successID)
    }
}

// MARK: - Helpers

extension MutualFundFlow {
    /// Pembelian dari isi langkah pembelian; nil bila rekening belum dipilih atau nominal belum diisi.
    var request: MutualFundPurchaseRequest? {
        guard let purchase = state.purchase, let account = purchase.account.value ?? nil,
            let amount = Decimal(string: amountDigits), amount > .zero
        else { return nil }
        return MutualFundPurchaseRequest(
            productID: purchase.product.id,
            accountID: account.id,
            amount: amount,
            currency: purchase.product.currency
        )
    }
}
