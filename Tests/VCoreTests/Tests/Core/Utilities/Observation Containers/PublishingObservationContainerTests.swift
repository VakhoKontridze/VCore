//
//  PublishingObservationContainerTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Combine
import Testing
@testable import VCore

struct PublishingObservationContainerTests {
    // MARK: Tests
    @Test
    func publishesEachNewValue() {
        let container: PublishingObservationContainer<Int> = .init(1)

        var output: [Int] = []
        let cancellable: AnyCancellable = container
            .publisher
            .sink { output.append($0) }

        container.value = 2
        container.value = 3

        #expect(output == [2, 3])
        #expect(container.value == 3)

        cancellable.cancel()
    }
}
