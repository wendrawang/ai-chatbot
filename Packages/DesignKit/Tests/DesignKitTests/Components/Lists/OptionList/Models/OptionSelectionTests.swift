//
//  OptionSelectionTests.swift
//  DesignKitTests
//
//  Created by Wendra on 12/11/26.
//

import Testing

@testable import DesignKit

/// Satu pilihan dan menu langsung selesai dan mengganti pilihan lama; banyak pilihan menyalakan dan mematikan centang
/// sampai dikonfirmasi, dan hasilnya urut sesuai daftar. Konfirmasi hanya menghitung centang yang masih ada di daftar.
struct OptionSelectionTests {
    private let items = ["a", "b", "c"].map { OptionItem(id: $0, title: $0.uppercased()) }

    @Test
    func aSingleChoiceFinishesAtOnceAndReplacesThePreviousOne() {
        var selection = OptionSelection(mode: .single, selectedIDs: ["a"])
        let isFinished = selection.toggle("c")
        #expect(isFinished)
        #expect(selection.ordered(in: items) == ["c"])
    }

    @Test
    func aNavigationChoiceFinishesAtOnceLikeASingleChoice() {
        var selection = OptionSelection(mode: .navigation, selectedIDs: [])
        let isFinished = selection.toggle("b")
        #expect(isFinished)
        #expect(selection.ordered(in: items) == ["b"])
    }

    @Test
    func multipleChoicesToggleAndWaitForTheConfirmation() {
        var selection = OptionSelection(mode: .multiple, selectedIDs: ["b"])
        let isFinished = [selection.toggle("c"), selection.toggle("a"), selection.toggle("b")]
        #expect(isFinished == [false, false, false])
        #expect(selection.ordered(in: items) == ["a", "c"], "urut sesuai daftar, bukan urutan ketukan")
    }

    @Test
    func anIDMissingFromTheListIsLeftOut() {
        let selection = OptionSelection(mode: .multiple, selectedIDs: ["b", "z"])
        #expect(selection.ordered(in: items) == ["b"])
    }

    @Test
    func anIDMissingFromTheListDoesNotEnableTheConfirmation() {
        let selection = OptionSelection(mode: .multiple, selectedIDs: ["z"])
        #expect(!selection.isConfirmable(in: items, isEmptyAllowed: false))
        #expect(selection.isConfirmable(in: items, isEmptyAllowed: true))
    }

    @Test
    func clearingEveryChoiceConfirmsOnlyWhenTheCallerAllowsIt() {
        var selection = OptionSelection(mode: .multiple, selectedIDs: ["a"])
        _ = selection.toggle("a")
        #expect(!selection.isConfirmable(in: items, isEmptyAllowed: false))
        #expect(selection.isConfirmable(in: items, isEmptyAllowed: true))
        #expect(selection.ordered(in: items).isEmpty)
    }
}
