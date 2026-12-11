//
//  MutualFundFlow+Purchase.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Langkah pembelian: sumber dana (daftar diambil saat sheet dibuka), nominal, syarat & ketentuan (diambil saat sheet
/// dibuka), lalu PIN ke host setelah Konfirmasi lolos (lihat `MutualFundFlow+Confirmation`). PIN diteruskan sekali dan
/// tidak disimpan.
extension MutualFundFlow {
    /// Konfirmasi aktif bila rekening dipilih, nominal diisi, syarat & ketentuan disetujui, dan tidak sedang memeriksa.
    var isPurchaseConfirmable: Bool {
        guard let purchase = state.purchase, purchase.isTermsAccepted, !purchase.isPreparing else { return false }
        return request != nil
    }

    /// "Batalkan" di langkah pembelian: kembali ke informasi produk yang sama.
    func backToReview() {
        guard state.outcome == nil else { return }
        preparedPurchase = nil
        clearPurchaseSession()
        state.purchase = nil
    }

    /// Masuk atau keluar langkah pembelian: daftar rekening, S&K, dan request yang masih berjalan dari langkah
    /// sebelumnya tidak berlaku.
    func clearPurchaseSession() {
        accountsRequestID = nil
        termsRequestID = nil
        accountOptions = nil
        accountContexts = [:]
        terms = nil
        termsContext = nil
    }

    /// Pesan kartu selesai di luar ACK lokal (`success-id` dari stream/history): data pembelian host tidak dipakai
    /// lagi, jadi dilepas. Sudah bersih = tidak ada perubahan yang diumumkan ke tampilan.
    func releasePurchaseData() {
        guard isHoldingPurchaseData else { return }
        preparedPurchase = nil
        clearPurchaseSession()
    }

    func loadAccounts() async {
        guard let currencyCode = state.purchase?.product.currency, accountOptions?.value == nil else { return }
        let requestID = UUID()
        accountsRequestID = requestID
        accountOptions = .loading
        let responses: [MutualFundAccountResponse]?
        do {
            responses = try await service.accounts(currencyCode: currencyCode)
        } catch {
            responses = nil
        }
        // Sheet ditutup lalu dibuka lagi: hanya request terbaru yang boleh mengisi daftar.
        guard accountsRequestID == requestID else { return }
        showAccounts(responses)
    }

    func selectAccount(_ accountID: String) {
        guard let account = accountOptions?.value?.first(where: { $0.id == accountID }) else { return }
        preparedPurchase = nil
        state.purchase?.account = account
    }

    func loadTerms() async {
        guard state.purchase != nil, terms?.value == nil else { return }
        let requestID = UUID()
        termsRequestID = requestID
        terms = .loading
        let response: MutualFundTermsResponse?
        do {
            response = try await service.terms()
        } catch {
            response = nil
        }
        guard termsRequestID == requestID else { return }
        showTerms(response)
    }

    /// Hanya S&K yang sudah dimuat (beserta data host-nya) yang bisa disetujui.
    func acceptTerms() {
        guard termsContext != nil else { return }
        state.purchase?.isTermsAccepted = true
    }

    /// Toggle biaya ikut dikirim ke host, jadi berubah = pemeriksaan host sebelumnya tidak berlaku lagi.
    func setFeeIncluded(_ isIncluded: Bool) {
        guard let purchase = state.purchase, purchase.isFeeIncluded != isIncluded else { return }
        preparedPurchase = nil
        state.purchase?.isFeeIncluded = isIncluded
    }

    /// PIN ke host. Nil = PIN ditolak (pesan di bawah titik PIN) atau form sudah tidak menunggu PIN. ACK gagal dilempar
    /// ke pemanggil supaya sheet PIN ditutup dulu sebelum host menampilkan error.
    func submit(pin: String) async throws -> MutualFundReceipt? {
        guard TransactionPIN.isValid(pin), state.outcome == nil, let prepared = preparedPurchase, prepared.isValidated
        else { return nil }
        clearPinError()
        do {
            let receipt = try await service.submit(prepared.request, preparation: prepared.preparation, pin: pin)
            preparedPurchase = nil
            // Transaksi selesai: data rekening host tidak disimpan lebih lama. PIN ditolak = tetap, bisa dicoba ulang.
            clearPurchaseSession()
            // Disalin lalu diganti sekali, supaya table hanya mengukur ulang baris satu kali.
            var finished = state
            finished.outcome = .purchased(receipt)
            finished.purchase = nil
            finished.review = nil
            state = finished
            return receipt
        } catch MutualFundSubmissionError.pinVerification(let message) {
            state.pinError = message ?? String()
            return nil
        }
    }

    func clearPinError() {
        guard state.pinError != nil else { return }
        state.pinError = nil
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
    /// Masih ada data pembelian (hasil pemeriksaan, rekening, atau S&K) yang bisa dilepas.
    var isHoldingPurchaseData: Bool {
        preparedPurchase != nil || accountOptions != nil || terms != nil || !accountContexts.isEmpty
            || termsContext != nil
    }

    /// Pembelian dari isi langkah pembelian; nil bila rekening belum dipilih atau nominal belum diisi.
    var request: MutualFundPurchaseRequest? {
        guard let purchase = state.purchase, let account = purchase.account,
            let amount, amount > .zero
        else { return nil }
        return MutualFundPurchaseRequest(
            productID: purchase.product.id,
            accountID: account.id,
            amount: amount,
            currency: purchase.product.currency,
            isFeeIncluded: purchase.isFeeIncluded
        )
    }
}

// MARK: - Host Data

private extension MutualFundFlow {
    /// Daftar rekening untuk sheet; data host-nya disimpan per rekening. Nil = gagal, data host lama dibiarkan.
    func showAccounts(_ responses: [MutualFundAccountResponse]?) {
        guard let responses else {
            accountOptions = .failed
            return
        }
        accountContexts = Dictionary(responses.map { ($0.account.id, $0.context) }) { _, latest in latest }
        accountOptions = .loaded(responses.map(\.account))
    }

    /// Isi S&K untuk sheet; data host-nya disimpan untuk `prepare`. Nil = gagal, data host lama dibiarkan.
    func showTerms(_ response: MutualFundTermsResponse?) {
        guard let response else {
            terms = .failed
            return
        }
        termsContext = response.context
        terms = .loaded(response.html)
    }
}
