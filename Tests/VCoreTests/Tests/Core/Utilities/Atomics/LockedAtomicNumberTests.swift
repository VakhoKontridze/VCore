//
//  LockedAtomicNumberTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 04.08.23.
//

import Foundation
import Testing
@testable import VCore

nonisolated struct LockedAtomicNumberTests {
    // MARK: Tests - Accessors
    @Test
    func readsValueWithoutChangingIt() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        let number1: Int = atomicNumber.get()
        #expect(number1 == 10)

        let number2: Int = atomicNumber.get()
        #expect(number2 == 10)
    }

    @Test
    func replacesValue() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        atomicNumber.set(20)

        let number: Int = atomicNumber.get()
        #expect(number == 20)
    }

    // MARK: Tests - Mutators
    @Test
    func addsToValue() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        atomicNumber.add(10)

        let number: Int = atomicNumber.get()
        #expect(number == 20)
    }

    @Test
    func incrementsValue() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        atomicNumber.increment()

        let number: Int = atomicNumber.get()
        #expect(number == 11)
    }

    @Test
    func decrementsValue() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        atomicNumber.decrement()

        let number: Int = atomicNumber.get()
        #expect(number == 9)
    }

    // MARK: Tests - Get and Pre-Mutators
    @Test
    func returnsNewValueAfterSetting() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        let number: Int = atomicNumber.setAndGet(20)
        #expect(number == 20)
    }

    @Test
    func returnsNewValueAfterAdding() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        let number: Int = atomicNumber.addAndGet(10)
        #expect(number == 20)
    }

    @Test
    func returnsNewValueAfterIncrementing() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        let number: Int = atomicNumber.incrementAndGet()
        #expect(number == 11)
    }

    @Test
    func returnsNewValueAfterDecrementing() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        let number: Int = atomicNumber.decrementAndGet()
        #expect(number == 9)
    }

    // MARK: Tests - Get and Post-Mutators
    @Test
    func returnsOldValueBeforeSetting() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        let number1: Int = atomicNumber.getAndSet(20)
        #expect(number1 == 10)

        let number2: Int = atomicNumber.get()
        #expect(number2 == 20)
    }

    @Test
    func returnsOldValueBeforeAdding() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        let number1: Int = atomicNumber.getAndAdd(10)
        #expect(number1 == 10)

        let number2: Int = atomicNumber.get()
        #expect(number2 == 20)
    }

    @Test
    func returnsOldValueBeforeIncrementing() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        let number1: Int = atomicNumber.getAndIncrement()
        #expect(number1 == 10)

        let number2: Int = atomicNumber.get()
        #expect(number2 == 11)
    }

    @Test
    func returnsOldValueBeforeDecrementing() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        let number1: Int = atomicNumber.getAndDecrement()
        #expect(number1 == 10)

        let number2: Int = atomicNumber.get()
        #expect(number2 == 9)
    }

    // MARK: Tests - Modify
    @Test
    func modifiesValue() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        atomicNumber.modify { $0 * 3 }

        #expect(atomicNumber.get() == 30)
    }

    @Test
    func returnsNewValueAfterModifying() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        let output: Int = atomicNumber.modifyAndGet { $0 * 3 }

        #expect(output == 30)
        #expect(atomicNumber.get() == 30)
    }

    @Test
    func returnsOldValueBeforeModifying() {
        let atomicNumber: LockedAtomicInteger = .init(value: 10)

        let output: Int = atomicNumber.getAndModify { $0 * 3 }

        #expect(output == 10)
        #expect(atomicNumber.get() == 30)
    }

    // MARK: Tests - Concurrency
    @Test
    func sumsConcurrentIncrementsExactly() {
        let atomicNumber: LockedAtomicInteger = .init()

        DispatchQueue.concurrentPerform(iterations: 1_000) { _ in
            atomicNumber.increment()
        }

        #expect(atomicNumber.get() == 1_000)
    }
}
