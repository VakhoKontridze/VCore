//
//  Task+SuspendUntilCancelled.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation

nonisolated extension Task where Success == Never, Failure == Never {
    // Suspends an operation that never finishes on its own, and throws once it's cancelled
    static func suspendUntilCancelled() async throws {
        let (stream, continuation): (AsyncStream<Void>, AsyncStream<Void>.Continuation) = AsyncStream.makeStream()

        await withTaskCancellationHandler(
            operation: {
                for await _ in stream {}
            },
            onCancel: {
                continuation.finish()
            }
        )

        try Task.checkCancellation()
    }
}
