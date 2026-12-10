//
//  MutualFundPreparation.swift
//  TanyaAI
//
//  Created by Wendra on 9/12/26.
//

/// Hasil pemeriksaan host sebelum PIN (mis. respons semua service saat Konfirmasi langkah 3), termasuk data langkah 2
/// yang masih dibutuhkan service PIN dan ACK. Host membuat tipe sendiri yang conform ke protocol ini; package hanya
/// menyimpan hasil pemeriksaan terakhir yang masih berlaku lalu meneruskannya ke `MutualFundService.submit`.
public protocol MutualFundPreparation {}
