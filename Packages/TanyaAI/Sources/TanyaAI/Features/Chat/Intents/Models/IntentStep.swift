//
//  IntentStep.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Langkah kartu bertahap milik intent, mis. "Langkah 1 · Pilih produk" dengan penghitung "1/5". Setiap intent
/// mendefinisikan langkahnya sendiri (biasanya enum), `IntentStepCard` yang menyusun teks dan bar progresnya.
protocol IntentStep {
    /// Nomor langkah, mulai dari satu.
    var number: Int { get }
    /// Nama langkah di bawah judul kartu.
    var title: ChatCopy { get }
    /// Jumlah langkah seluruh alur, termasuk yang belum dibangun.
    static var total: Int { get }
}
