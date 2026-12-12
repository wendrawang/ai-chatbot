//
//  MutualFundFlow+Confirmation.swift
//  TanyaAI
//
//  Created by Wendra on 10/12/26.
//

import Foundation

/// "Konfirmasi" langkah pembelian: pemeriksaan host, konfirmasi yang disetujui nasabah (bila ada), lalu validasi
/// sebelum PIN. Selama host memeriksa atau memvalidasi, isi kartu terlihat tapi terkunci dan Konfirmasi menjadi
/// loading.
extension MutualFundFlow {
    /// Pemeriksaan host dengan data detail produk yang dibeli, rekening terpilih, dan S&K yang disetujui. Ada
    /// konfirmasi = `.confirmation` (validasi menunggu persetujuan); tanpa konfirmasi = validasi langsung, `.pin` bila
    /// lolos. Nil = gagal (host menampilkan error miliknya), isi form berubah, atau kartu sudah dibuang bridge.
    func prepare() async -> MutualFundSheetRequest? {
        guard isPurchaseConfirmable, isTransactable, let request, let detail = details[request.productID]?.context,
            let account = accountContexts[request.accountID], let terms = termsContext
        else { return nil }
        preparedPurchase = nil
        state.purchase?.isPreparing = true
        defer { state.purchase?.isPreparing = false }
        let response: MutualFundPreparationResponse
        do {
            response = try await service.prepare(request, detail: detail, account: account, terms: terms)
        } catch {
            guard isTransactable else { return nil }
            service.presentError(error)
            return nil
        }
        guard isWaiting(for: request) else { return nil }
        // Konfirmasi berisi spasi/baris baru saja = tanpa konfirmasi, supaya sheet konfirmasi tidak tampil kosong.
        let confirmation = response.confirmation.flatMap {
            $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : $0
        }
        preparedPurchase = MutualFundPreparedPurchase(
            request: request,
            preparation: response.preparation,
            confirmation: confirmation
        )
        if confirmation != nil { return .confirmation }
        return await validatePrepared() ? .pin : nil
    }

    /// Konfirmasi disetujui: validasi host lalu PIN. True = sheet PIN boleh dibuka.
    func acceptConfirmation() async -> Bool {
        guard let purchase = state.purchase, !purchase.isPreparing, preparedPurchase?.isValidated == false else {
            return false
        }
        state.purchase?.isPreparing = true
        defer { state.purchase?.isPreparing = false }
        return await validatePrepared()
    }

    /// Konfirmasi dibatalkan: Konfirmasi berikutnya memeriksa ulang dari awal.
    func cancelConfirmation() {
        guard preparedPurchase?.isValidated == false else { return }
        preparedPurchase = nil
    }

    /// Isi sheet konfirmasi untuk pembelian yang menunggu persetujuan.
    var pendingConfirmation: String? {
        guard let prepared = preparedPurchase, !prepared.isValidated else { return nil }
        return prepared.confirmation
    }
}

// MARK: - Helpers

private extension MutualFundFlow {
    /// Validasi host untuk hasil pemeriksaan yang tersimpan; lolos = hasil validasi yang dikirim bersama PIN.
    func validatePrepared() async -> Bool {
        // Sesi habis atau pesan sudah selesai selama `prepare`: validasi tidak dijalankan.
        guard let prepared = preparedPurchase, isTransactable else { return false }
        let preparation: any MutualFundPreparation
        do {
            preparation = try await service.validatePurchase(prepared.request, preparation: prepared.preparation)
        } catch {
            preparedPurchase = nil
            guard isTransactable else { return false }
            service.presentError(error)
            return false
        }
        guard isWaiting(for: prepared.request), preparedPurchase?.request == prepared.request else { return false }
        preparedPurchase?.preparation = preparation
        preparedPurchase?.isValidated = true
        return true
    }

    /// Kartu masih menunggu jawaban untuk `request` ini: masih boleh bertransaksi, masih di langkah pembelian, dan isi
    /// form sama.
    func isWaiting(for request: MutualFundPurchaseRequest) -> Bool {
        isTransactable && state.purchase != nil && state.outcome == nil && self.request == request
    }
}
