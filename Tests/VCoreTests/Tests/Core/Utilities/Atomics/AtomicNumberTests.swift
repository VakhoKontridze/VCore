//
//  AtomicNumberTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 10.05.22.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct AtomicNumberTests {
    // MARK: Tests - Accessors
    @Test
    func readsValueWithoutChangingIt() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        let number1: Int = await atomicNumber.get()
        #expect(number1 == 10)

        let number2: Int = await atomicNumber.get()
        #expect(number2 == 10)
    }

    @Test
    func replacesValue() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        await atomicNumber.set(20)

        let number: Int = await atomicNumber.get()
        #expect(number == 20)
    }

    // MARK: Tests - Mutators
    @Test
    func addsToValue() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        await atomicNumber.add(10)

        let number: Int = await atomicNumber.get()
        #expect(number == 20)
    }

    @Test
    func incrementsValue() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        await atomicNumber.increment()

        let number: Int = await atomicNumber.get()
        #expect(number == 11)
    }

    @Test
    func decrementsValue() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        await atomicNumber.decrement()

        let number: Int = await atomicNumber.get()
        #expect(number == 9)
    }

    // MARK: Tests - Get and Pre-Mutators
    @Test
    func returnsNewValueAfterSetting() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        let number: Int = await atomicNumber.setAndGet(20)
        #expect(number == 20)
    }

    @Test
    func returnsNewValueAfterAdding() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        let number: Int = await atomicNumber.addAndGet(10)
        #expect(number == 20)
    }

    @Test
    func returnsNewValueAfterIncrementing() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        let number: Int = await atomicNumber.incrementAndGet()
        #expect(number == 11)
    }

    @Test
    func returnsNewValueAfterDecrementing() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        let number: Int = await atomicNumber.decrementAndGet()
        #expect(number == 9)
    }

    // MARK: Tests - Get and Post-Mutators
    @Test
    func returnsOldValueBeforeSetting() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        let number1: Int = await atomicNumber.getAndSet(20)
        #expect(number1 == 10)

        let number2: Int = await atomicNumber.get()
        #expect(number2 == 20)
    }

    @Test
    func returnsOldValueBeforeAdding() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        let number1: Int = await atomicNumber.getAndAdd(10)
        #expect(number1 == 10)

        let number2: Int = await atomicNumber.get()
        #expect(number2 == 20)
    }

    @Test
    func returnsOldValueBeforeIncrementing() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        let number1: Int = await atomicNumber.getAndIncrement()
        #expect(number1 == 10)

        let number2: Int = await atomicNumber.get()
        #expect(number2 == 11)
    }

    @Test
    func returnsOldValueBeforeDecrementing() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        let number1: Int = await atomicNumber.getAndDecrement()
        #expect(number1 == 10)

        let number2: Int = await atomicNumber.get()
        #expect(number2 == 9)
    }

    // MARK: Tests - Modify
    @Test
    func modifiesValue() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        await atomicNumber.modify { $0 * 3 }

        let number: Int = await atomicNumber.get()
        #expect(number == 30)
    }

    @Test
    func returnsNewValueAfterModifying() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        let output: Int = await atomicNumber.modifyAndGet { $0 * 3 }

        #expect(output == 30)

        let number: Int = await atomicNumber.get()
        #expect(number == 30)
    }

    @Test
    func returnsOldValueBeforeModifying() async {
        let atomicNumber: AtomicInteger = .init(value: 10)

        let output: Int = await atomicNumber.getAndModify { $0 * 3 }

        #expect(output == 10)

        let number: Int = await atomicNumber.get()
        #expect(number == 30)
    }
}
