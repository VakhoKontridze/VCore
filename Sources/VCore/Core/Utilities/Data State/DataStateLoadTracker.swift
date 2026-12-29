//
//  DataStateLoadTracker.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 29/12/26.
//

public import Combine
import Foundation

/// Reports every load that shows `loading`, such as to record the ones that take too long.
///
/// `fetchDataState`, `QueryDataStateLoader`, and `PaginatedDataStateLoader` report to `shared` by themselves.
/// Refresh or revalidation that keeps the shown value isn't reported, as `View` doesn't wait for it.
/// Without a subscriber, a report does nothing.
///
///     DataStateLoadTracker
///         .shared
///         .onEndSubject
///         .sink { (load, result) in print(load.function, result) }
///         .store(in: &cancellables)
///
/// State that is filled by hand can report its loads too:
///
///     let load: DataStateLoad = DataStateLoadTracker.shared.start()
///     itemsState = .loading
///
///     do {
///         itemsState = .success(try await itemRepository.fetchItems())
///         DataStateLoadTracker.shared.end(load, result: .success)
///
///     } catch {
///         itemsState = .failure(error)
///         DataStateLoadTracker.shared.end(load, result: .failure)
///     }
///
public final class DataStateLoadTracker {
    // MARK: Properties
    /// Shared instance of `DataStateLoadTracker`.
    public static let shared: DataStateLoadTracker = .init()

    /// Sends a load as it starts.
    public let onStartSubject: PassthroughSubject<DataStateLoad, Never> = .init()

    /// Sends a load as it ends.
    public let onEndSubject: PassthroughSubject<(DataStateLoad, DataStateLoad.Result), Never> = .init()

    private var lastID: UInt64 = 0

    // MARK: Initializers
    /// Initializes `DataStateLoadTracker`.
    public init() {}

    // MARK: Operations
    /// Reports that a load started, and returns it for `end(_:result:)`.
    public func start(
        fileID: String = #fileID,
        function: String = #function
    ) -> DataStateLoad {
        lastID &+= 1

        let load: DataStateLoad = .init(
            id: lastID,
            fileID: fileID,
            function: function
        )

        onStartSubject.send(load)

        return load
    }

    /// Reports that a load ended.
    ///
    /// Call it once per load.
    public func end(_ load: DataStateLoad, result: DataStateLoad.Result) {
        onEndSubject.send((load, result))
    }
}
