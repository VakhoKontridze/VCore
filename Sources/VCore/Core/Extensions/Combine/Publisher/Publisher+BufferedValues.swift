//
//  Publisher+BufferedValues.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 02.12.26.
//

public import Combine
import Foundation

nonisolated extension Publisher where Failure == Never {
    /// Elements from `Publisher` as an `AsyncSequence`, buffered so that none are dropped.
    ///
    /// `values` requests one element at a time, so `PassthroughSubject` drops every element
    /// sent while the loop is busy, such as a second send in the same turn.
    /// `bufferedValues` holds them until the loop asks for them, and delivers every element in order.
    ///
    ///     final class Model {
    ///         private let subject: PassthroughSubject<Int, Never> = .init()
    ///         private var subscriptionTask: Task<Void, Never>?
    ///
    ///         init() {
    ///             subscriptionTask = Task { [weak self, subject] in
    ///                 for await value in subject.bufferedValues {
    ///                     self?.handle(value)
    ///                 }
    ///             }
    ///         }
    ///
    ///         deinit {
    ///             subscriptionTask?.cancel()
    ///         }
    ///
    ///         private func handle(_ value: Int) {}
    ///     }
    ///
    public var bufferedValues: AsyncPublisher<Publishers.Buffer<Self>> {
        buffer(size: .max, prefetch: .keepFull, whenFull: .dropNewest).values
    }
}

nonisolated extension Publisher {
    /// Elements from `Publisher` as a throwing `AsyncSequence`, buffered so that none are dropped.
    ///
    /// `values` requests one element at a time, so `PassthroughSubject` drops every element
    /// sent while the loop is busy, such as a second send in the same turn.
    /// `bufferedValues` holds them until the loop asks for them, and delivers every element in order.
    public var bufferedValues: AsyncThrowingPublisher<Publishers.Buffer<Self>> {
        buffer(size: .max, prefetch: .keepFull, whenFull: .dropNewest).values
    }
}
