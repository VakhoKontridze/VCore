//
//  QueryDataStateLoaderTests.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation
import Testing
@testable import VCore

struct QueryDataStateLoaderTests {
    // MARK: Tests - Fetch
    @Test
    func resolvesCachedValueWithoutLoading() async {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()

        loader.fetch(
            cached: { 7 },
            operation: { try await operation.run(1) },
            onError: { _ in }
        )

        #expect(loader.state.success == 7)

        await Task.settle()

        #expect(operation.callCount == 0)
    }

    @Test
    func showsLoadingUntilOperationResolvesOnCacheMiss() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()

        loader.fetch(
            cached: { nil },
            operation: { try await operation.run(1) },
            onError: { _ in }
        )

        #expect(loader.state.toName() == .loading)

        try await operation.waitForCall(count: 1)
        operation.succeed()
        try await Task.waitUntil { loader.state.success != nil }

        #expect(loader.state.success == 1)
    }

    @Test
    func writesFailureAndReportsErrorOnce() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()
        let errorRecorder: ErrorRecorder = .init()

        operation.fail()

        loader.fetch(
            operation: { try await operation.run(1) },
            onError: { errorRecorder.errors.append($0) }
        )

        try await Task.waitUntil { loader.state.toName() == .failure }
        await Task.settle()

        #expect(loader.state.toName() == .failure)
        #expect(errorRecorder.errors.count == 1)
    }

    @Test
    func dropsSupersededLoad() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()

        loader.fetch(
            operation: { try await operation.run(1) },
            onError: { _ in }
        )

        try await operation.waitForCall(count: 1)

        loader.fetch(
            operation: { try await operation.run(2) },
            onError: { _ in }
        )

        try await operation.waitForCall(count: 2)
        operation.succeed()
        try await Task.waitUntil { loader.state.success == 2 }
        await Task.settle()

        #expect(loader.state.success == 2)
    }

    @Test
    func resetReturnsToIdleAndDropsLoadInFlight() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()

        loader.fetch(
            operation: { try await operation.run(1) },
            onError: { _ in }
        )

        try await operation.waitForCall(count: 1)

        loader.reset()
        operation.succeed()
        await Task.settle()

        #expect(loader.state.toName() == .idle)
    }

    // MARK: Tests - Refresh
    @Test
    func refreshBypassesCacheAndKeepsShownValueWhileReloading() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()

        loader.fetch(
            cached: { 1 },
            operation: { try await operation.run(1) },
            onError: { _ in }
        )

        loader.fetch(
            isRefresh: true,
            cached: { 1 },
            operation: { try await operation.run(2) },
            onError: { _ in }
        )

        try await operation.waitForCall(count: 1)

        #expect(loader.state.success == 1)

        operation.succeed()
        try await Task.waitUntil { loader.state.success == 2 }

        #expect(operation.callCount == 1)
    }

    @Test
    func failedRefreshKeepsShownValueAndReportsError() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()
        let errorRecorder: ErrorRecorder = .init()

        loader.fetch(
            cached: { 1 },
            operation: { try await operation.run(1) },
            onError: { _ in }
        )

        operation.fail()

        loader.fetch(
            isRefresh: true,
            operation: { try await operation.run(2) },
            onError: { errorRecorder.errors.append($0) }
        )

        try await Task.waitUntil { errorRecorder.errors.count == 1 }

        #expect(loader.state.success == 1)
    }

    // MARK: Tests - Revalidation
    @Test
    func revalidationKeepsShownValueWhileReloading() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()

        loader.fetch(
            cached: { 1 },
            operation: { try await operation.run(1) },
            onError: { _ in }
        )

        loader.fetch(
            isRevalidation: true,
            cached: { nil },
            operation: { try await operation.run(2) },
            onError: { _ in }
        )

        try await operation.waitForCall(count: 1)

        #expect(loader.state.success == 1)
        #expect(loader.isRevalidating)

        operation.succeed()
        try await Task.waitUntil { loader.state.success == 2 }

        #expect(!loader.isRevalidating)
    }

    @Test
    func failedRevalidationKeepsShownValueAndStops() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()
        let errorRecorder: ErrorRecorder = .init()

        loader.fetch(
            cached: { 1 },
            operation: { try await operation.run(1) },
            onError: { _ in }
        )

        operation.fail()

        loader.fetch(
            isRevalidation: true,
            operation: { try await operation.run(2) },
            onError: { errorRecorder.errors.append($0) }
        )

        try await Task.waitUntil { errorRecorder.errors.count == 1 }

        #expect(loader.state.success == 1)
        #expect(!loader.isRevalidating)
    }

    // MARK: Tests - Cancellation
    @Test(arguments: [CancellationError() as any Error, URLError(.cancelled) as any Error])
    func cancelledFirstLoadReturnsToIdleWithoutReportingError(error: any Error) async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let errorRecorder: ErrorRecorder = .init()

        loader.fetch(
            operation: { throw error },
            onError: { errorRecorder.errors.append($0) }
        )

        #expect(loader.state.toName() == .loading)

        try await Task.waitUntil { loader.state.toName() == .idle }
        await Task.settle()

        #expect(errorRecorder.errors.isEmpty)
    }

    @Test(arguments: [CancellationError() as any Error, URLError(.cancelled) as any Error])
    func cancelledRevalidationKeepsShownValueAndStops(error: any Error) async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let errorRecorder: ErrorRecorder = .init()

        loader.fetch(
            cached: { 1 },
            operation: { 1 },
            onError: { _ in }
        )

        loader.fetch(
            isRevalidation: true,
            operation: { throw error },
            onError: { errorRecorder.errors.append($0) }
        )

        #expect(loader.isRevalidating)

        try await Task.waitUntil { !loader.isRevalidating }
        await Task.settle()

        #expect(loader.state.success == 1)
        #expect(errorRecorder.errors.isEmpty)
    }

    @Test
    func supersededCancelledLoadDoesNotResetNewerLoad() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()
        let firstOperationFinished: FinishedRecorder = .init()

        loader.fetch(
            operation: {
                do {
                    try await Task.suspendUntilCancelled()

                } catch {
                    firstOperationFinished.isFinished = true
                    throw error
                }

                return 1
            },
            onError: { _ in }
        )

        loader.fetch(
            operation: { try await operation.run(2) },
            onError: { _ in }
        )

        try await operation.waitForCall(count: 1)
        try await Task.waitUntil { firstOperationFinished.isFinished }
        await Task.yield()

        #expect(loader.state.toName() == .loading)

        operation.succeed()
        try await Task.waitUntil { loader.state.success == 2 }
    }

    // MARK: Tests - Async Fetch
    @Test
    func asyncFetchShowsLoadingAndReturnsValue() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()

        let task: Task<Int, any Error> = .init {
            try await loader.fetch(operation: { try await operation.run(1) })
        }

        try await operation.waitForCall(count: 1)

        #expect(loader.state.toName() == .loading)

        operation.succeed()

        #expect(try await task.value == 1)
        #expect(loader.state.success == 1)
    }

    @Test
    func asyncFetchWritesFailureAndRethrows() async {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()

        operation.fail()

        await #expect(throws: HeldOperation.OperationError.self) {
            try await loader.fetch(operation: { try await operation.run(1) })
        }

        #expect(loader.state.toName() == .failure)
    }

    @Test
    func asyncFailedRefreshKeepsShownValueAndRethrows() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()

        try await loader.fetch(operation: { 1 })

        operation.fail()

        await #expect(throws: HeldOperation.OperationError.self) {
            try await loader.fetch(isRefresh: true, operation: { try await operation.run(2) })
        }

        #expect(loader.state.success == 1)
    }

    @Test
    func asyncCancelledRefreshKeepsShownValue() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()

        try await loader.fetch(operation: { 1 })

        let task: Task<Int, any Error> = .init {
            try await loader.fetch(isRefresh: true, operation: { try await operation.run(2) })
        }

        try await operation.waitForCall(count: 1)

        task.cancel()
        operation.succeed()

        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(loader.state.success == 1)
    }

    @Test
    func asyncCancelledLoadReturnsToIdle() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()

        let task: Task<Int, any Error> = .init {
            try await loader.fetch(operation: { try await operation.run(1) })
        }

        try await operation.waitForCall(count: 1)

        task.cancel()
        operation.succeed()

        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(loader.state.toName() == .idle)
    }

    @Test
    func asyncCancelledURLSessionRequestThrowsCancellationErrorAndReturnsToIdle() async {
        let loader: QueryDataStateLoader<Int> = .init()

        await #expect(throws: CancellationError.self) {
            try await loader.fetch(operation: { throw URLError(.cancelled) })
        }

        #expect(loader.state.toName() == .idle)
    }

    @Test
    func asyncFetchDropsSupersededResult() async throws {
        let loader: QueryDataStateLoader<Int> = .init()
        let operation: HeldOperation = .init()

        let firstTask: Task<Int, any Error> = .init {
            try await loader.fetch(operation: { try await operation.run(1) })
        }

        try await operation.waitForCall(count: 1)

        let secondTask: Task<Int, any Error> = .init {
            try await loader.fetch(operation: { try await operation.run(2) })
        }

        try await operation.waitForCall(count: 2)
        operation.succeed()

        #expect(try await firstTask.value == 1)
        #expect(try await secondTask.value == 2)
        #expect(loader.state.success == 2)
    }

    // MARK: Types
    private final class ErrorRecorder {
        var errors: [any Error] = []
    }

    private final class FinishedRecorder {
        var isFinished: Bool = false
    }
}
