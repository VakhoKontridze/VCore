//
//  Deprecations.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 10/9/21.
//

public import Combine
import Foundation

nonisolated extension CachedKeyedManagedTask {
    @available(*, deprecated, renamed: "values")
    public var value: [Key: Success]? { values }
}

nonisolated extension ImageProgressMemoryCache {
    @available(*, deprecated, renamed: "cancel(key:)")
    public func delete(key: ImageProgressMemoryCacheOriginalKey, cancel: Bool) {
        if cancel {
            self.cancel(key: key)
        }
    }

    @available(*, deprecated, renamed: "cancel(key:cancelAllSizes:)")
    public func delete(
        key: ImageProgressMemoryCacheResizedKey,
        deleteAllSizes: Bool,
        cancel: Bool
    ) {
        if cancel {
            self.cancel(key: key, cancelAllSizes: deleteAllSizes)
        }
    }

    @available(*, deprecated, renamed: "cancelAll(type:)")
    public func deleteAll(type: ImageProgressMemoryCacheCacheType, cancel: Bool) {
        if cancel {
            cancelAll(type: type)
        }
    }
}

extension ModalPresenterContext {
    @available(*, deprecated, renamed: "onPresentPublisher")
    public var presentPublisher: AnyPublisher<Void, Never> { onPresentPublisher }

    @available(*, deprecated, renamed: "onDismissPublisher")
    public var dismissPublisher: AnyPublisher</*completion:*/() -> Void, Never> { onDismissPublisher }

    @available(*, deprecated, renamed: "onDimmingViewTapActionPublisher")
    public var dimmingViewTapActionPublisher: AnyPublisher<Void, Never> { onDimmingViewTapActionPublisher }
}

nonisolated extension UnknownCaseRepresentable {
    @available(*, deprecated, message: "Use '== .unknown' instead")
    public var isUnknown: Bool { self == .unknown }
}
