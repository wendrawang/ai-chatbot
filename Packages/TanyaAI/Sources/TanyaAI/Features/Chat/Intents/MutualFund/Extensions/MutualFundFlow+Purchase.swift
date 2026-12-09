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
        preparedPurchase = nil
        endPurchaseSession()
        state.purchase = nil
    }

    /// Langkah pembelian baru: rekening, S&K, dan request yang masih berjalan dari langkah sebelumnya tidak berlaku.
    func startPurchaseSession() {
        endPurchaseSession()
        purchaseID = UUID()
    }

    func endPurchaseSession() {
        purchaseID = nil
        accountsRequestID = nil
        termsRequestID = nil
        accountOptions = nil
        terms = nil
    }

    func loadAccounts() async {
        guard let currencyCode = state.purchase?.product.currency, accountOptions?.value == nil else { return }
        let requestID = UUID()
        accountsRequestID = requestID
        accountOptions = .loading
        let result: IntentLoad<[MutualFundAccount]>
        do {
            result = .loaded(try await service.accounts(currencyCode: currencyCode))
        } catch {
            result = .failed
        }
        // Sheet ditutup lalu dibuka lagi: hanya request terbaru yang boleh mengisi daftar.
        guard accountsRequestID == requestID else { return }
        accountOptions = result
    }

    func selectAccount(_ accountID: String) {
        guard let account = accountOptions?.value?.first(where: { $0.id == accountID }) else { return }
        preparedPurchase = nil
        state.purchase?.account = .loaded(account)
    }

    func loadTerms() async {
        guard let productID = state.purchase?.product.id, terms?.value == nil else { return }
        let requestID = UUID()
        termsRequestID = requestID
        terms = .loading
        let result: IntentLoad<String>
        do {
            result = .loaded(try await service.terms(productID: productID))
        } catch {
            result = .failed
        }
        guard termsRequestID == requestID, state.purchase?.product.id == productID else { return }
        terms = result
    }

    func acceptTerms() {
        state.purchase?.isTermsAccepted = true
    }

    /// Toggle biaya ikut dikirim ke host, jadi berubah = pemeriksaan host sebelumnya tidak berlaku lagi.
    func setFeeIncluded(_ isIncluded: Bool) {
        guard let purchase = state.purchase, purchase.isFeeIncluded != isIncluded else { return }
        preparedPurchase = nil
        state.purchase?.isFeeIncluded = isIncluded
    }

    /// Pemeriksaan host sebelum PIN dengan data host dari detail produk yang dibeli. True = sheet PIN boleh dibuka dan
    /// pembelian beserta hasil pemeriksaannya disimpan untuk PIN; gagal = host menampilkan error miliknya. Isi form
    /// yang berubah selama pemeriksaan, atau kartu yang sudah dibuang bridge, tidak membuka PIN.
    func prepare() async -> Bool {
        guard isPurchaseConfirmable, let request, let detail = details[request.productID]?.context else { return false }
        preparedPurchase = nil
        state.purchase?.isPreparing = true
        defer { state.purchase?.isPreparing = false }
        let preparation: any MutualFundPreparation
        do {
            preparation = try await service.prepare(request, detail: detail)
        } catch {
            guard !isDetached else { return false }
            service.presentError(error)
            return false
        }
        guard !isDetached, state.purchase != nil, state.outcome == nil, self.request == request else { return false }
        preparedPurchase = MutualFundPreparedPurchase(request: request, preparation: preparation)
        return true
    }

    /// PIN ke host. Nil = PIN ditolak (pesan di bawah titik PIN) atau form sudah tidak menunggu PIN. ACK gagal dilempar
    /// ke pemanggil supaya sheet PIN ditutup dulu sebelum host menampilkan error.
    func submit(pin: String) async throws -> MutualFundReceipt? {
        guard TransactionPIN.isValid(pin), state.outcome == nil, let prepared = preparedPurchase else { return nil }
        clearPinError()
        do {
            let receipt = try await service.submit(prepared.request, preparation: prepared.preparation, pin: pin)
            preparedPurchase = nil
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
    /// Pembelian dari isi langkah pembelian; nil bila rekening belum dipilih atau nominal belum diisi.
    var request: MutualFundPurchaseRequest? {
        guard let purchase = state.purchase, let account = purchase.account.value ?? nil,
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
