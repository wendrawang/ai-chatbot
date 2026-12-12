//
//  HostServicesDouble.swift
//  TanyaAITests
//
//  Created by Wendra on 23/11/26.
//

@testable import TanyaAI

@MainActor
final class HostServicesDouble: TanyaAIHostServices {
    private let service: ReferenceLetterServiceDouble
    private let mutualFundService: MutualFundServiceDouble?
    private(set) var referenceLetterReadCount = 0

    init(
        service: ReferenceLetterServiceDouble? = nil,
        mutualFund: MutualFundServiceDouble? = nil
    ) {
        self.service = service ?? ReferenceLetterServiceDouble()
        mutualFundService = mutualFund
    }

    var referenceLetter: ReferenceLetterService? {
        referenceLetterReadCount += 1
        return service
    }

    var mutualFund: MutualFundService? { mutualFundService }
}
