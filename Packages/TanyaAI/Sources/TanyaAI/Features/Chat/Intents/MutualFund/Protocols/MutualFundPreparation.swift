//
//  MutualFundPreparation.swift
//  TanyaAI
//
//  Created by Wendra on 9/12/26.
//

/// Hasil pemeriksaan host sebelum PIN (respons service saat Konfirmasi langkah 3 dan validasi setelah konfirmasi),
/// termasuk data langkah 2 yang masih dibutuhkan service PIN dan ACK. Host membuat tipe sendiri yang conform ke
/// protocol ini; package hanya menyimpan hasil terakhir yang masih berlaku lalu meneruskannya ke `validatePurchase` dan
/// `submit`.
public protocol MutualFundPreparation {}
