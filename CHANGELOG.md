# Change Log

## 9.3.0(120)

API

- `VCoreLocalizationProvider.castingErrorDescription` property requirement is added
- `VCoreLocalizationProvider.imageRepositoryErrorImageNotInCacheDescription` property requirement is added
- `VCoreLocalizationProvider.imageRepositoryErrorFailedToCreateImageDescription` property requirement is added
- `VCoreLocalizationProvider.imageRepositoryErrorFailedToResizeImageDescription` property requirement is added
- `VCoreLocalizationProvider.keychainServiceErrorFailedToGetDescription` property requirement is added
- `VCoreLocalizationProvider.keychainServiceErrorFailedToSetDescription` property requirement is added
- `VCoreLocalizationProvider.keychainServiceErrorFailedToDeleteDescription` property requirement is added
- `VCoreLocalizationProvider.unknownCaseEncodingErrorDescription` property requirement is added
- `VCoreLocalizationProvider.userDefaultsServiceErrorFailedToGetDescription` property requirement is added
- `VCoreLocalizationProvider.userDefaultsServiceErrorFailedToSetDescription` property requirement is added
- `VCoreLocalizationProvider.userDefaultsServiceErrorFailedToDeleteDescription` property requirement is added
- `VCoreLocalizationProvider.withTimeoutErrorTimeoutDescription` property requirement is added
- `VCoreLocalizationProvider.withTimeoutErrorFailedToGetResultDescription` property requirement is added
- `CastingError`, `ImageRepositoryError`, `KeychainServiceError`, `UserDefaultsServiceError`, and `WithTimeoutError` now read their descriptions from `VCoreLocalizationProvider`, so that an app can localize them

Core - Extensions

- `Data.sha256HexString` property is added, that returns SHA-256 digest as a hexadecimal `String`
- `Publisher.bufferedValues` property is added, that delivers elements as an `AsyncSequence` without dropping the ones sent while the loop is busy, unlike `values`
- `now` parameter is added to `Date.age(inCalendar:now:)`, defaulting to the current date, so that age can be read at another date
- `fallback` parameter is added to `Locale.isEquivalent(to:fallback:)`, defaulting to `Locale.current`, so that missing identifiers can fall back to another locale
- `ProcessInfo.isTestsRun` property is added, that indicates if process is running for tests, when `XCTestConfigurationFilePath` is set
- `withTimeout(of:isolation:timeout:timeoutError:operation:)` now reports a cancelled `URLSession` request, which fails with `URLError.cancelled`, as `CancellationError`
- `View` extension methods are now main-actor isolated, inheriting isolation from `View`, instead of being marked `nonisolated`
- `Int` raw value is removed from `OptionalComparisonNilOrder`
- Issue with `Color` and `UIColor` hex `String` initializers, and `#color` macro, reading `String` that isn't six hex digits as a wrong color is fixed. One with `0x` prefix, inner space, or non-ASCII digit is no longer read
- Issue with `UIImage.init(size:color:)` multiplying the size by display's scale is fixed
- Issue with `UIImage.cropped(to:)` cropping the wrong part of an image that isn't oriented up, when its scale differs from display's, is fixed

Core - Global Functions

- `TODO(_:)` and `FIXME(_:)` now log their message at `critical` level before calling `fatalError`, which no longer carries the message

Core - Macros

- `MemberwiseInitializableParameterDefaultValue.nil` case is added, that gives a `let` `Optional` property a `nil` default value in `MemberwiseInitializable`'s initializer, without a warning
- A value listed by name in `MemberwiseInitializable`'s `parameterDefaultValues` now keeps its default beside the `"*": .omit` wildcard, which previously removed it

Core - Services

- `KeychainServiceError.domain` is changed to `com.vakhtang-kontridze.vcore.keychain-service`
- `UserDefaultsServiceError.domain` is changed to `com.vakhtang-kontridze.vcore.user-defaults-service`
- `LocalizationManager` is no longer main-actor isolated, and synchronizes its state with a lock, so that it can localize from `nonisolated` code
- Issue with `MockKeychainService.setCodable(key:value:)` and `MockKeychainService.getCodable(key:)` deadlocking is fixed
- Issue with `MockUserDefaultsService.setCodable(key:value:)` reading `jsonEncoder` without synchronization is fixed
- `MockImageRepositoryFetchWorker` no longer subclasses `DefaultImageRepositoryFetchWorker`, and forwards to one instead
- Issue with `ImageMemoryCacheResizedKey`, `ImageDiskCacheResizedKey`, and `ImageProgressMemoryCacheResizedKey` rounding a side under 4 points, or a side that scales to zero, down to zero, so that tiny sizes shared one key, is fixed

Core - Utilities

- `AtomicContainer` and `AtomicNumber` now require `Sendable` values, and a `@Sendable` closure in `modify`
- `CachedManagedTask.seed(value:)` and `CachedKeyedManagedTask.seed(key:value:)` methods are added, that cache a value obtained outside `run`, such as one returned by a write
- `CastingError.domain` is changed to `com.vakhtang-kontridze.vcore.casting`
- `CastingError.code` is changed to `1`
- `CastingError.fromType` and `CastingError.toType` properties are added, and `CastingError.description` no longer names the types
- `GlobalAtomicInteger` and `GlobalSessionManager` are now `struct`s that can't be initialized
- `UnknownCaseDecodable` is added, that decodes a raw value it doesn't know as `unknown`, instead of throwing
- `UnknownCaseCodable` is added, that also throws `UnknownCaseEncodingError.unknownCase` when `unknown` is encoded
- `UnknownCaseEncodingError` is added
- `UnknownCaseRepresentable` is added, that marks a domain `enum` with an `unknown` case, with `isUnknown` and `knownCases` properties
- `Decoder.containsUnknownKeys(knownKeys:type:)` method is added, that indicates if keyed container holds keys this build doesn't know
- `ManagedTask.run(operation:)` and `KeyedManagedTask.run(key:operation:)` now throw `CancellationError` for a cancelled waiter, or after a reset cancels the operation, instead of returning the shared result or rethrowing the shared error
- `ManagedTask`, `KeyedManagedTask`, `CachedManagedTask`, and `CachedKeyedManagedTask` now report a cancelled `URLSession` request, which fails with `URLError.cancelled`, as `CancellationError`
- `reset` and `resetAll` with `cancelForAllWaiters` set to `false` on `ManagedTask`, `KeyedManagedTask`, `CachedManagedTask`, and `CachedKeyedManagedTask` now cancel an operation only when no caller waits on it, instead of when at most one does, so that a reset before a refresh no longer cancels another caller's operation. A kept operation runs to its end for its waiters, even if they all leave, while a later call starts a new one
- `CachedManagedTask` and `CachedKeyedManagedTask` no longer cache the value of an operation that a reset kept running, as it may predate the reset
- `PlatformInterfaceOrientation` now conforms to `Sendable`
- `PublishedPropertyWrapperPublisher` is now `nonisolated`
- `DataState` is added, that describes `idle`, `loading`, `success`, and `failure` states of a fetched value, with `mutate(_:)` and `aggregate(_:)` methods
- `AggregateError` is added, that combines failures of `DataState.aggregate(_:)`
- `fetchDataState(object:state:task:isRefresh:fetch:)` and `fetchDataState(object:states:key:task:isRefresh:fetch:)` global functions are added, that fill a `DataState` through `ManagedTask` or `KeyedManagedTask`
- `View.autoLoad(_:isEnabled:perform:)` method is added, that performs an action whenever `DataState` is `idle`
- `View.onDataAvailable(_:isEnabled:performsOnlyOnce:perform:)` method is added, that performs an action when `DataState` becomes `success`
- `QueryDataStateLoader` is added, that holds a `DataState` fetched for an external parameter, with latest-wins loads
- `PaginatedDataState`, `PaginatedDataStateLoader`, and `PaginatedDataStateLoaderPage` are added, that page through a cursor-based list
- `View.autoLoad(loader:isEnabled:onError:)` method is added, that loads the first page of `PaginatedDataStateLoader` whenever its content is `idle`, or after a reset, even one right after a load starts
- `DataStateLoadTracker` and `DataStateLoad` are added, that report every load that shows `loading` as it starts and ends, such as to record slow ones. `fetchDataState`, `QueryDataStateLoader`, and `PaginatedDataStateLoader` report by themselves, and take defaulted `fileID` and `function` parameters
- `AuthorizedRequestHeaderFields` is added, that passes only `authorization` as `Bearer \(token)`, for a request whose body isn't JSON, such as a media download
- `DigitalTimeFormatter` now formats its components through `%lld`, so that a day count past `Int32.max` is no longer truncated
- Issue with `DigitalTimeFormatter.string(from:roundingRule:)` crashing for `Double` that isn't finite, or doesn't fit in `Int`, is fixed, as it now returns `nil`
- `ModuleVersion.versionString(showsPatch:)`, `ModuleVersion.description`, and `ModuleVersion.id` now hide a patch of `0`, unless `showsPatch` is `true`, so that `1.0` and `1.0.0`, which are equal, read the same
- Issue with `ModuleVersion` hashing a missing patch differently from `0` is fixed, so that `1.0` and `1.0.0`, which are equal, no longer sit twice in `Set`
- Issue with `ModuleVersion.init(string:)` skipping a component that is empty, or isn't a number, is fixed, so that a malformed `String`, such as `1..2`, `.5`, or `1.`, now returns `nil`
- `LayoutDirectionVertical.toEdgeSet` now returns `Edge.Set`, instead of `Edge`
- `AnyMultipartFormDataFile.files(key:)` requirement is added, through which a custom type returns the files that it's made of, so that `MultipartFormDataBuilder` sends them, instead of silently dropping them
- Issue with `MultipartFormDataBuilder` sending `NSNumber` `1` and `0`, such as ones read from JSON `Data` or an `Encodable` object, as `true` and `false` is fixed
- Issue with `MultipartFormDataBuilder` sending an `Array` nested in `Array` as its description is fixed, as each element is now sent under its own key, such as `key[0][1]`
- Issue with `MultipartFormDataBuilder` sending JSON `null` as the text `<null>`, and Swift `nil` as the text `nil`, is fixed, as they're now left out, while the rest of an `Array` keeps its indexes
- Issue with `MultipartFormDataBuilder` sending an `Optional` value of a type such as `Decimal` as its description, such as `Optional(7)`, is fixed

Data - Repositories

- `ImageRepository.imageFetchWorker`, `ImageRepository.imageMemoryCache`, `ImageRepository.imageDiskCache`, and `ImageRepository.imageProgressMemoryCache` properties are removed, and `DefaultImageRepository` and `MockImageRepository` now hold them privately
- `originalImageFromMemoryCache(parameter:)`, `resizedImageFromMemoryCache(parameter:size:)`, `copyImagesInCache(sourceParameter:destinationParameter:)`, `deleteOriginalImageFromCache(parameter:)`, `deleteResizedImageFromCache(parameter:size:deleteAllSizes:)`, `deleteAllImagesFromCache(imageMemoryCacheType:imageDiskCacheType:imageProgressMemoryCacheType:)`, and `evictDiskCacheIfNeeded()` methods are added to `ImageRepository`, through which `ImageStore` now reaches the caches

Presentation

- Issue with `TouchSensitiveContainer` releasing its pressed state early after quick repeated taps is fixed
- Issue with `AlignedGridLayout` moving a subview that still fits to the next row is fixed
- Issue with `AlignedGridLayout` leaving an empty row above the first subview, when it's nearly as wide as the container, or wider, is fixed
- Issue with `AlignedGridLayout` adding the height of a taller subview that starts a row to the gap above that row is fixed
- Issue with `AlignedGridLayout` reporting a height that cuts off the last row, when its last subview isn't the tallest, is fixed
- Issue with `AlignedGridLayout` overflowing with a subview that's wider than the container is fixed, as the subview is now proposed the container's width, so that its text wraps or truncates
- Issue with `CarouselUICollectionViewFlowLayout` multiplying the content offset by the scrolling velocity, which made even a slight flick move to the farthest visible item once the carousel was scrolled away from its start, is fixed, so that it rests at the visible item closest to where scrolling would stop on its own, and a flick too light to reach another item moves by one
- Issue with `CarouselUICollectionViewFlowLayout.indexOfCenterItem(inDeceleratedEndedScrollView:)` returning the index of an earlier item, when the section's inset is wider than half of an item and spacing, is fixed
- `Int` raw value is removed from `InfiniteScrollingPaginationState`
- `InfiniteScrollingUITableViewDelegate.tableViewDidScrollToBottom(sender:)` method is renamed to `infiniteScrollingTableViewDidScrollToBottom(infiniteScrollingTableView:)`
- `InfiniteScrollingUICollectionViewDelegate.collectionViewDidScrollToBottom(sender:)` method is renamed to `infiniteScrollingCollectionViewDidScrollToBottom(infiniteScrollingCollectionView:)`

Presentation - Modal Presenter

- `Int` raw value is removed from `ModalPresenterRootAppearance.DimmingViewTapAction`
- `ModalPresenterContext.onPresentPublisher`, `ModalPresenterContext.onDismissPublisher`, and `ModalPresenterContext.onDimmingViewTapActionPublisher` properties are added
- `ModalPresenterContext.presentPublisher`, `ModalPresenterContext.dismissPublisher`, and `ModalPresenterContext.dimmingViewTapActionPublisher` are deprecated in favor of `ModalPresenterContext.onPresentPublisher`, `ModalPresenterContext.onDismissPublisher`, and `ModalPresenterContext.onDimmingViewTapActionPublisher`

## [9.2.0(119)](https://github.com/VakhoKontridze/VCore/releases/tag/9.2.0) — 2026 10 23

Core - Extensions

- `NSImage.byPreparingForDisplay()` method is added, that decodes image ahead of its first draw
- `Comparable.clamped(to:)`, `Comparable.clamp(to:)`, `Comparable.clamped(min:max:)`, and `Comparable.clamp(min:max:)` methods are added
- `View.onScrollGeometryChange(of:action:)` methods are added, that omit the type parameter of `View.onScrollGeometryChange(for:of:action:)`
- `UIApplication.topmostViewController(inWindow:)` now skips a `UIViewController` that is being dismissed, so that a `UIViewController` presented from the result is shown

Core - Utilities

- `SurfaceStyle` is added, that describes a solid `Color` or Liquid Glass surface
- `GenericStateSurfaceStyle` is added, that describes a solid `Color` or Liquid Glass surface with state-bound colors
- `SurfaceStyle.color` and `GenericStateSurfaceStyle.colors` properties are added, that return colors of a solid `Color` surface, or tint colors of a Liquid Glass surface
- `SurfaceStyle.isGlass` and `GenericStateSurfaceStyle.isGlass` properties are added, that indicate if surface is Liquid Glass
- `View.surfaceStyle(_:in:)` and `View.surfaceStyle(_:state:in:)` methods are added, that draw a `SurfaceStyle` or a `GenericStateSurfaceStyle` behind a `View`, with state overloads for `EnabledPressedDisabled`, `EnabledFocusedDisabled`, `EnabledPressedLoadingDisabled`, and `OffOnPressedDisabled`

Data & Domain Helpers

- `ImageRepository` work, including disk caching, decoding, and resizing, now runs off the main actor
- `DefaultImageRepository` now decodes images before caching them in memory, so a cached image is ready to draw
- `DefaultImageRepository` now writes to `ImageDiskCache` in a detached background task, after returning the image
- `ImageStore` now evicts `ImageDiskCache` in the background, and inside a background task on iOS

Presentation

- `ParameterizedProgressView` is added, that presents `ProgressView` configured with `ProgressViewParameters`

Presentation - Modal Presenter

- `ModalPresenterContext.safeAreaInsets` no longer includes keyboard while it's shown, which moved a modal pinned to the bottom edge by keyboard height, and a focused modal twice, with `ModalPresenterRootAppearance.keyboardResponsivenessStrategy`
- `ModalPresenterContext.keyboardInset` property is added, that returns height that keyboard covers above the bottom safe area inset, so that a modal that doesn't hold focus can stay above keyboard
- `ModalPresenterContext.keyboardAnimation` property is added, that returns animation of the latest keyboard change, with which `keyboardInset` can be animated

## [9.1.1(118)](https://github.com/VakhoKontridze/VCore/releases/tag/9.1.1) — 2026 10 19

Core - Utilities

- `KeyedManagedTask.keys` property is added, that returns keys with an in-flight operation
- `CachedKeyedManagedTask.value` property is renamed to `values`, and is no longer optional
- `CachedKeyedManagedTask.value(key:)` method is added

Data & Domain Helpers

- `ImageProgressMemoryCache` is rebuilt on `KeyedManagedTask`, so cancelling one waiter no longer cancels an image fetch shared with others
- `ImageProgressMemoryCache` API is changed to `run(key:operation:)`, `cancel(key:)`, `cancel(key:cancelAllSizes:)`, and `cancelAll(type:)`
- `DefaultImageProgressMemoryCache.Configuration` is removed
- `ImageRepositoryCachePolicy.returnCacheDataDontLoad` no longer joins an in-flight fetch
- `copy(sourceParameter:destinationParameter:)` method is added to `ImageMemoryCache` and `ImageDiskCache`, that copies original image and all of its resized images to another parameter
- `ImageStore.originalImageFromMemoryCache(parameter:)` and `ImageStore.resizedImageFromMemoryCache(parameter:size:)` methods are added, that read cached images synchronously
- `ImageStore.copyImagesInCache(sourceParameter:destinationParameter:)` method is added

## [9.1.0(117)](https://github.com/VakhoKontridze/VCore/releases/tag/9.1.0) — 2026 10 12

General

- Appearances can now be initialized via a mutation closure

Core - Extensions

- `Image.init(systemName:weight:)` and `Image.init(systemNameAndDefault:weight:)` now support macOS

## [9.0.0(116)](https://github.com/VakhoKontridze/VCore/releases/tag/9.0.0) — 2026 09 15

General

- Minimum SDK version is increased to iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, and visionOS 2.0
- Previously deprecated symbols are removed

Core - Macros

- `rawType` and `conformances` parameters are added to `CaseNameGeneration` macro

Core - Services

- `default` in `ImageRepositoryCacheStorage` is changed from `memory` to `all`
- `MockKeychainService` is no longer compiled behind `DEBUG` flag
- `MockNetworkReachabilityService` is no longer compiled behind `DEBUG` flag
- `MockUserDefaultsService` is no longer compiled behind `DEBUG` flag

Core - Utilities

- `isVisible` is added to `KeyboardObserver`
- `reposition` method is added to `KeyboardObserver`
- `value` property is added to `CachedManagedTask` and `CachedKeyedManagedTask`
- Initializers are added to custom `Result` types

Date & Domain Helpers

- `MockImageRepository` is no longer compiled behind `DEBUG` flag

Extra - File Templates

- File templates are removed

## [8.2.0(115)](https://github.com/VakhoKontridze/VCore/releases/tag/8.2.0) — 2026 06 03

Core - Extensions

- `withTimeout(...)` method is added, that performs asynchronous operation with a timeout
- `UIImage.scaledDown(toDimension:)' method is renamed to `UIImage.scaledDown(toMinDimension:)` and `UIImage.scaledDown(toMaxDimension:)` method is added
- `NSImage.jpegData(compressionQuality:)` method is added, that returns `Data` that contains the image in JPEG format

Core - Macros

- `OptionSetRepresentation` no longer requires specifying `rawValue` as a generic type

Core - Services

- `KeychainService` is replaced with `DefaultNKeychainService` and `KeychainService` `protocol`
- `NetworkReachabilityService` is replaced with `DefaultNetworkReachabilityService` and `NetworkReachabilityService` `protocol`
- `UserDefaultsService` is replaced with `DefaultUserDefaultsService` and `UserDefaultsService` `protocol`

Core - Utilities

- `SendableTask` is added
- `CachedManagedTask` and `CachedKeyedManagedTask` are added, that help with caching existing managed tasks
- `modifyAndGet(_:)` method is added to `AtomicInteger`
- `modifyAndGet(_:)` method is added to `LockedAtomicInteger`

Data & Domain Helpers

- `ImageStore` and `ImageRepository` are added

Presentation

- `PaddedUIView` is added, that pads underlying `UIView`
- `appearanceDelay` is added to `ProgressViewParameters`

## [8.1.0(114)](https://github.com/VakhoKontridze/VCore/releases/tag/8.1.0) — 2026 05 04

Core - Macros

- `CaseNameGeneration` is added, that generates `CaseName` `enum` and helper methods to a declaration

## [8.0.1(113)](https://github.com/VakhoKontridze/VCore/releases/tag/8.0.1) — 2026 04 24

General

- Compiler crash caused by Swift 6.3 is fixed

Core - Extensions

- `UILabel.singleLineHeight` and `UILabel.multiLineHeight(width:text:)` are deprecated

## [8.0.0(112)](https://github.com/VakhoKontridze/VCore/releases/tag/8.0.0) — 2026 04 09

General

- Minimum Swift language version is increased to `6.3`
- Minimum SDK version is increased to iOS 17.0, macOS 14.0, tvOS 17.0, and watchOS 10.0
- Previously deprecated symbols are removed
- UI Models are renamed to Appearances

Presentation

- `ContentWrappingSheetContainerView` is added, that can be used to to wrap content within sheet
- `CoordinatingNavigationStackOO` is removed, as it's obsoleted by `CoordinatingNavigationStack`
- `ViewResettingContainerOO` is removed, as it's obsoleted by `ViewResettingContainer`
- `InfiniteScrollingTableView` now has it's own Appearance. `paginationOffset` has been moved from the view itself to Appearance.
- `InfiniteScrollingCollectionView` now has it's own Appearance
- `NSLayoutConstraint` helpers have been removed
- `ViewResettingContainer` is removed

Presentation - Modal Presenter

- Presentation Host is renamed to Modal Presenter
- Modal Presenter will now pass `PlatformInterfaceOrientation` via the environment
- `ModalPresenterDataSourceCache` is replaced with `View.withLastNonNil(_:content:)`
- `View.presentationHostLayer(...)` is renamed to `View.modalPresenterRoot(...)`, and it takes `ModalPresenterRoot` as parameter
- `View.presentationHost(...)` is renamed to `View.modalPresenterLink(...)`, and it takes `ModalPresenterLink` as parameter

Core - Extensions

- `View.getPlatformInterfaceOrientation(_:)` method is added that retrieves `PlatformInterfaceOrientation` from `View`
- `View.applyModifier(_:)` is renamed to `View.apply(_:)`
- `View.safeAreaMargins(edges:insets:)` is removed, as it's obsoleted by `View.safeAreaPaddings(edges:insets:)`
- `View.getBounds(of:_:)` is removed, as it's obsoleted by `View.onGeometryChange(for:of:_:)`
- `View.getFrame(in:_:)` is removed, as it's obsoleted by `View.onGeometryChange(for:of:_:)`
- `View.getSize(_:)` is removed, as it's obsoleted by `View.onGeometryChange(for:of:_:)`
- `View.withDisabledKeyboardResponsiveness(regions:edges:)` and `UIHostingController.overrideBehaviors(_:)` are removed, as they broke in iOS 26.0, and are generally unsafe to use
- `Array.asyncSorted(by:)` and `Array.asyncSort(by:)` methods are removed
- `UIView.withTranslatesAutoresizingMaskIntoConstraints(_:)` method is removed
- `View.getInterfaceOrientation(_:)` is renamed to `View.onInterfaceOrientationChange(action:)`
- `View.getNestedSize(_:)` is renamed to `View.onNestedSizeChange(action:)`
- `View.getWindow(_:)` is renamed to `View.onMoveToWindow(action:)`
- `Array.removeIfPresent(_:)` and `Array.removeIfPresent(contentsOf:)` methods are removed
- `View.onFirstAppear(_:)` is replaced with `View.onAppear(_:)` that passes `Bool`
- `View.onFirstDisappear(_:)` is removed
- `JSONDecoder.decode(from:)` method is added
- `Collection.allMatch(_:)` is renamed to `Collection.allSatisfy(_:)`
- `Collection.containsAnyItem(fromCollection:)` method is removed
- `KeyPathInitializableEnumeration` is replaced with an extension
- `View.stableRefreshable(action:)` is added, that ensures `View` stability during a refresh

Core - Global Functions

- Global exclusive or `^^` is removed

Core - Macros

- Key can now be omitted from `CKGCodingKey`, if it's same as the property name

Core - Services

- `LocalizationManager` is now `Observable`
- `NetworkReachabilityService` is now `Observable`

Core - Utilities

- Fixed issue with `KeyboardObserver` failing to calculate offset when there are multiple `UIWindow`s
- `KeyboardObserver` is now `Observable`
- `KeyboardObserverUIModel` is removed, and properties are moved within the `KeyboardObserver`
- `AsyncStreamingObservationContainer` is added, that triggers an `AsyncStream` when a value changes
- `SensoryFeedbackTrigger` is added, that allows for the trigger of sensory feedback without specifying underlying triggering types
- `PlatformInterfaceOrientation` is added
- `withBasicAnimation(_:body:completion:)` method is removed, as it's obsoleted by `withAnimation(_:completionCriteria:_:completion:)`
- `ObservableContainerOO` is removed, as it's obsoleted by `ObservableContainer`
- `DeviceOrientationObserverOO` is removed, as it's obsoleted by `DeviceOrientationObserver`
- `VCoreError` is replaced with `BaseErrorProtocol`
- `StringRepresentable` is removed
- `EdgeInsets_LeadingTrailingTopBottom` is removed in favor of `EdgeInsets`, and members are transferred as an extension
- `EdgeInsets_LeadingTrailing` is renamed to `EdgeInsetsHorizontal`
- `EdgeInsets_HorizontalVertical` is renamed to `EdgeInsetsAxis`
- `EdgeInsets_TopBottom` is renamed to `EdgeInsetsVertical`
- `LayoutDirectionHorizontal` is removed in favor of `LayoutDirection`, and members are transferred as an extension
- `ManagedTask` and `KeyedManagedTask` are added, that help with `Task` management from domain objects

## [7.5.2(111)](https://github.com/VakhoKontridze/VCore/releases/tag/7.5.2) — 2025 05 25

General

- Minimum Swift language version is increased to `6.1`

## [7.5.1(110)](https://github.com/VakhoKontridze/VCore/releases/tag/7.5.1) — 2025 05 25

Other

- Bug fixes and improvements

## [7.5.0(109)](https://github.com/VakhoKontridze/VCore/releases/tag/7.5.0) — 2025 03 27

Views

- `isTapEnabled` property is added to `TouchSensitiveContainer`

Macros

- Error diagnostics is improved
- `MemberwiseInitializable` will no longer throw errors when empty `Dictionary` is used for `externalParameterNames` and `parameterDefaultValues` parameters
- `"*": .omit` wildcard can now be used in `parameterDefaultValues` in `MemberwiseInitializable` to remove all default values from parameters

Documentation

- Presentation Host documentation is added

## [7.4.0(108)](https://github.com/VakhoKontridze/VCore/releases/tag/7.4.0) — 2025 01 28

Global Functions

- `areEqual(_:_:tolerance:)` function is added, that returns `Bool` indicating if values are equal within a given tolerance

Extensions

- `Range.reversedArray(_:)` and `ClosedRange.reversedArray(_:)` will now have a default value of `true`
- `StringProtocol.contains(_:)` method that takes `CharacterSet` `Array` is replaced by `StringProtocol.contains(any:)` and `StringProtocol.contains(all:)`

Other

- `Swift Syntax` dependency now points to updated remote repository

## [7.3.0(107)](https://github.com/VakhoKontridze/VCore/releases/tag/7.3.0) — 2025 01 17

Extensions

- Due to `View.onPreferenceChange(_:perform:)` taking `@Sendable` closure as of Xcode 16.2, several secondary methods have been added, to avoid assigning retrieved values to a captured `Binding`: `View.getBounds(of:assignTo:)`, `View.getFrame(in:assignTo:)`, `View.getNestedSize(assignTo:)`, `View.getSafeAreaInsets(ignoredKeyboardSafeAreaEdges:assignTo:)`, `View.getSize(assignTo:)`, `View.getWidth(assignTo:)`, `View.getHeight(assignTo:)`

## [7.2.0(106)](https://github.com/VakhoKontridze/VCore/releases/tag/7.2.0) — 2024 12 12

Services and Managers - Presentation Host

- `preferredDimmingViewColor` is added to `PresentationHostUIModel`, that overrides a shared dimming view color, when only current modal is presented

Helpers - Architectural Pattern Helpers

- `AlertButtonConvertible` conformance is added to `Never`
- `ConfirmationDialogButtonConvertible` conformance is added to `Never`
- `UIAlertButtonConvertible` conformance is added to `Never`
- `UIActionSheetButtonConvertible` conformance is added to `Never`

## [7.1.1(105)](https://github.com/VakhoKontridze/VCore/releases/tag/7.1.1) — 2024 10 24

Models

- Issue with data persistence when mutating `PublishedKeychainStorage` via `ObservableObject` is fixed

## [7.1.0(104)](https://github.com/VakhoKontridze/VCore/releases/tag/7.1.0) — 2024 10 24

General

- Most `public` and `open` types now conform to `Sendable` `protocol`

Models

- `PublishedKeychainStorage` is added that can be used in `ObservableObject`s
- `Clamped` property wrapper is deprecated
- `OldValueCache` property wrapper is deprecated

Extensions

- `TaskGroup.childTaskValues(isolation:)` and `ThrowingTaskGroup.childTaskValues(isolation:)` methods are added, that collect and return child task values
- Secondary `Array.binaryAppend(_:by:)` method is added, that takes `KeyPath` as a predicate

Helpers - Architectural Pattern Helpers

- `AlertParameters` is no longer bound by `MainActor`
- `UIAlertParameters` is no longer bound by `MainActor`

## [7.0.1(103)](https://github.com/VakhoKontridze/VCore/releases/tag/7.0.1) — 2024 09 20

Services and Managers

- `LocalizationManager` now conforms to `ObservableObject`
- Deadlock in `LocalizationManager` is fixed
- `NetworkReachabilityService` now conforms to `ObservableObject`
- Issue with Combine publishers in `NetworkReachabilityService` is fixed

## [7.0.0(102)](https://github.com/VakhoKontridze/VCore/releases/tag/7.0.0) — 2024 09 20

General

- Minimum Swift language version is increased to `6.0`
- Minimum SDK version is increased to iOS 16.0, macOS 13.0, tvOS 16.0, and watchOS 9.0
- Previously deprecated symbols are removed

Views

- `HVStack` is removed, as it's obsoleted by `Layout`
- `View.navigationLink(isActive:destination)` is removed, as it's obsoleted by `View.navigationDestination(isPresented:destination:)`

Models

- `AbsoluteFractionMeasurement` is added, that represents absolute or fractional values
- `RectCorner` is removed, as it's obsoleted by `View.clipShape(.rect(...))` and `UnevenRoundedRectangle`

Services and Managers

- `UserDefaultsService` is added, that performs get, set, and delete `UserDefaults` operations. This is particularly useful with a lack of support for property wrappers within the `Observable` framework.
- `KeyboardObserver` is added, that observes changes in keyboard frame

Services and Managers - Presentation Host

- Presentation Host API overhauled. It now works on overlay principle, and not modal `UIViewController` presentation.
- Presentation Host API now supports all platforms
- Configuration with interactive modal and pass through dimming view is now possible

Extensions

- `DispatchSemaphore.withLock(_:)` method is added, that executes a block of code with a lock, similar to `NSLock`
- `RectangleCornerRadii` initializers are added, that initialize `RectangleCornerRadii` with various configurations
- `View.dynamicTypeSize(type:)` method is added, that sets `DynamicTypeSize` based on `DynamicTypeSizeType`
- `View.withDisabledKeyboardResponsiveness(regions:edges:)` method is added, that disables keyboard avoidance using `UIHostingController.overrideBehaviors(_:)` API
- `UIViewController.dismissKeyboardOnOutsideTap` functionality is transferred to `UIView`
- `Sequence.count(where:)` method is removed, as it's obsoleted by a method of the same name
- `View.cornerRadius(_:corners:)` is removed, as it's obsoleted by `UnevenRoundedRectangle`
- `View.cornerRadius(_:uiCorners:)` is removed, as it's obsoleted by `UnevenRoundedRectangle`
- `EnvironmentValues.safeAreaInsets` is removed
- `withContinuousObservationTracking(of:on:execute:)` method is removed

Macros

- `OptionSetRepresentation` macro will now generate `all` member
- `CaseDetection` macro is removed
- `EnvironmentValueGeneration` is removed, as it's obsoleted by `Entry`

## [6.5.2(101)](https://github.com/VakhoKontridze/VCore/releases/tag/6.5.2) — 2024 08 12

Other

- Privacy Manifest is added

## [6.5.1(100)](https://github.com/VakhoKontridze/VCore/releases/tag/6.5.1) — 2024 08 02

Other

- Build issue caused by unsafe flags in Swift settings is fixed

## [6.5.0(99)](https://github.com/VakhoKontridze/VCore/releases/tag/6.5.0) — 2024 07 09

Extra - File Templates

- SwiftUI MV template is added

## [6.4.0(98)](https://github.com/VakhoKontridze/VCore/releases/tag/6.4.0) — 2024 06 06

Services and Managers

- `getCodable(key:)`, `setCodable(key:value:)`, and `deleteCodable(key:)` methods are added in `KeychainService`

Macros

- `CKGCodingKey` is renamed to `CKGProperty`
- `CKGCodingKeyIgnored` macro is removed. `CodingKeysGeneration` macro will ignore all properties not marked with `CKGProperty`.
- `accessLevelModifier` parameter will now be inherited from type, instead of defaulting to `internal` in `CaseDetection`, `CodingKeysGeneration`, `MemberwiseInitializable`, and `OptionSetRepresentation`

## [6.3.0(97)](https://github.com/VakhoKontridze/VCore/releases/tag/6.3.0) — 2024 05 23

Macros

- `MemberwiseInitializable` macro is added, that generates a memberwise initializer

## [6.2.0(96)](https://github.com/VakhoKontridze/VCore/releases/tag/6.2.0) — 2024 05 09

Extensions

- `AttributedString.init(string:attributeContainers:)` no longer throws
- `AttributedString.init(string:attributeContainers:)` can now process special characters, such as `<`, `>`, and `\`
- `Optional.isOptionalLess(than:order:comparison:)` method is added, that returns a `Bool` indicating whether current value is less than that of the second argument with given the `OptionalComparisonNilOrder`
- `Image.init(systemNameAndDefault:weight:)` initializer is added, as a non-throwing counterpart to the existing initializer

Extra - File Templates

- UIKit Xcode templates are removed
- Completion-based Gateway Xcode template is removed

## [6.1.2(95)](https://github.com/VakhoKontridze/VCore/releases/tag/6.1.2) — 2024 04 26

Helpers - Architectural Pattern Helpers

- Issue with `View.alert(parameters:)` not setting `nil` to `AlertParameters` if no custom button is provided is fixed
- Issue with `ConfirmationDialog.alert(parameters:)` not setting `nil` to `ConfirmationDialogParameters` if no custom button is provided is fixed

## [6.1.1(94)](https://github.com/VakhoKontridze/VCore/releases/tag/6.1.1) — 2024 04 22

Services and Managers

- Deprecated API in `LocalizationManager` is now marked as unavailable

## [6.1.0(93)](https://github.com/VakhoKontridze/VCore/releases/tag/6.1.0) — 2024 04 22

Models

- `PublishingObservationContainer` is added, that triggers a `Publisher` when a value changes
- Conformance to `Comparable` `protocol` is removed from `GenericStateModel` due to ambiguous API

Services and Managers

- `LocalizationManager` API is overhauled

Extensions

- `View.addOpenURLAction(_:)` method is added, that inserts `OpenURLAction` in the `Environment`. This method can be paired with `AttributedString`'s initializers to create a tappable `Text`.

Helpers

- `KeyPathInitializableEnumeration.aCase(key:value)` is replaced with `KeyPathInitializableEnumeration.init(key:value)`

Macros

- `EnvironmentValueGeneration` macro is added, that adds `EnvironmentKey` to a declaration
- `NonInitializable` is renamed to `Uninitializable`

## [6.0.1(92)](https://github.com/VakhoKontridze/VCore/releases/tag/6.0.1) — 2024 03 07

Macros

- `CodingKeysGeneration` macro will no longer generate `CodingKeys`, if property list is not provided

Extra - File Templates

- Xcode templates now support Swift Packages

## [6.0.0(91)](https://github.com/VakhoKontridze/VCore/releases/tag/6.0.0) — 2024 02 18

General

- Package now partially supports visionOS 1.0
- Colors are overhauled to better support other platforms
- Previously deprecated symbols are removed

Views

- Crashes in `TouchSensitiveContainer` on tvOS are fixed, and view is marked as unavailable
- `defaultDisclosureGroupPadding` is renamed to `systemDisclosureGroupPadding`, and `systemDisclosureGroupContentHeight` is introduced to better leverage the `DisclosureGroup` API

Models

- `VCoreError` API is updated

Services and Managers - Presentation Host

- Presentation API is massively simplified
- Presentation Host no longer queues modals
- `View.presentationHost(...)` now takes `onPresent` and `onDismiss` parameters
- `presentationHostPresentationMode`, embedded in the `Environment`, is now `Optional`
- `keyboardResponsivenessStrategy` is now non-`Optional`, and instead has `none` instance
- `Documentation/Presentation Host Examples and Tests` is added to package

Services and Managers - Localization Manager

- `LocalizationManager` no longer offers an API for overriding `Bundle`s
- `LocalizationKeyProvider` is removed, as it's obsoleted by the String catalog API

Helpers

- JSON type casting helpers are removed due to ambiguous API

Extensions

- `Color.primaryInverted` property is added, that can be used for inverted primary content
- `Color.dynamic(_:_:)` method is added, that generates it's color data dynamically
- `Color.platformDynamic(_:_:)` method is added, that generates it's color data dynamically for each platform
- `UIColor.dynamic(_:_:)` method is added, that generates it's color data dynamically
- `NSColor.dynamic(_:_:)` method is added, that generates it's color data dynamically
- `View.onFirstDisappear(perform:)` method is added, that performs an action before `View` disappears for the first time
- `AttributedString.init(_:attributeContainers:)` initializer is added, that initializes `AttributedString` with child `AttributedString` components created from mapping tag names to `AttributeContainer`s
- Due to ambiguous API, `Color.init(_:hex:)`, `Color.init(hex:)`, `Color.init(display3PHex:)` methods will no longer accept non-`6` digit codes, and instead would take `opacity`/`alpha` parameter

Global Functions

- `VCoreLogError(...)` and `VCoreLogWarning(...)` functions are removed in favor of native `Logger` API

- Due to ambiguous API, `color(_:hex:)` macro (with `String`) will no longer accept non-`6` digit code, and instead would take `opacity` parameter

## [5.3.1(90)](https://github.com/VakhoKontridze/VCore/releases/tag/5.3.1) — 2024 01 23

Other

- Bug fixes and improvements

## [5.3.0(89)](https://github.com/VakhoKontridze/VCore/releases/tag/5.3.0) — 2024 01 12

Extensions

- `Bundle.name` property is added that returns the `Bundle` name
- `Color(_:hex:)` initializer now takes `opacity` parameter, and no longer allows hex values that are not in `6`-digit format
- `Set.insert(contentsOf:)` method is added, that inserts `Sequence` in the `Set`
- Setter is added to `StringProtocol.subscript(_:)`
- `UIColor(hex:)` and `UIColor(displayP3Hex:)` initializers now take `opacity` parameter, and no longer allows hex values that are not in `6`-digit format

Global Functions

- `FIXME(_:fileID:file:line:function:)` method is added

Macros

- `CaseDetection` macro is added, that adds computed properties to `enum` to represent each `case`
- `color(_:hex:)` macro is added, that creates a non-optional `Color` from `String` or `UInt`
- `CodingKeysGeneration`, `CKGCodingKey`, and `CKGCodingKeyIgnored` macros are added, that add `CodingKeys` to a declaration
- `NonInitializable` macro is added, that adds `private` initializer to declaration, preventing object creation
- `OptionSetRepresentation` macro is added, that adds an `OptionSet` from `struct` that contains a nested `Options` `enum`
- `url(_:)` macro is added, that creates a non-optional `URL` from `String`

## [5.2.1(88)](https://github.com/VakhoKontridze/VCore/releases/tag/5.2.1) — 2023 12 08

Views

- Deprecation messages for `FetchDelegatingAsyncImage` and `FetchDelegatingCompletionImage` are fixed

## [5.2.0(87)](https://github.com/VakhoKontridze/VCore/releases/tag/5.2.0) — 2023 12 07

Views

- `PlainList` is added, that wraps `List` and removed all decoration
- `removesImageOnParameterChange` is added to `FetchDelegatingAsyncImage` and `FetchDelegatingCompletionImage`
- `tapCount` is added to `TouchSensitiveContainer`
- Issue with `TouchSensitiveContainer` when embedded inside `List` is fixed
- `FetchDelegatingAsyncImage` is moved to [VComponents](https://github.com/VakhoKontridze/VComponents) as `VFetchingAsyncImage`
- `FetchDelegatingCompletionImage` is removed

Models

- `map(_:)` method is added to `EdgeInsets`s, that returns itself containing the results of mapping the given closure over the values
- `map(_:)` method is added to `GenericStateModel`s, that returns itself containing the results of mapping the given closure over the values

Services and Managers

- `LocalizationManager.localizedInStringCatalog(...)` method is added to support String catalog API

Extensions

- `Array.removeIfPresent(_:)` and `Array.removeIfPresent(contentsOf:)` methods are added, that remove elements if they are present
- `Collection.nonEmpty` property is added, that returns non-empty `Collection`, or `nil`.
- `ProcessInfo.isPreview` property is added, that indicates if process is running for previews
- `Numeric.nonZero` property is added, that return non-zero sized `Numeric`, or `nil`.
- `withContinuousObservationTracking(of:on:execute:)` method is added, that tracks access to properties in a `class`-type continuously
- `View.inlineNavigationTitle(_:)` method is added with `LocalizedStringKey`
- `View.rotationEffectWithFrame(angle:)` method is added, that rotates `View`'s rendered output around the specified point, while adjusting the frame
- `UIImage.averageColor` method is added, that returns average `UIColor`
- `NSImage.init(size:color)` initializer is added, that initializes `NSImage` with `CGSize` and `NSColor`
- `NSImage.byPreparingThumbnail(ofSize:)` method is added, that returns a thumbnail

Extra - File Templates

- SwiftUI Xcode templates are updated for iOS 17.0

## [5.1.0(86)](https://github.com/VakhoKontridze/VCore/releases/tag/5.1.0) — 2023 11 11

Views

- `TouchSensitiveContainer` now supports tvOS

Servies and Managers

- `LocalizationManager` now emits notifications using Combine
- `NetworkReachabilityService` now emits notifications using Combine

Services and Managers - Presentation Host

- Issue with Xcode previews is fixed

Helpers - Architectural Pattern Helpers

- `attributes` is added to `AlertParameters` for additional customization
- `attributes` is added to `ConfirmationDialogParameters` for additional customization
- `attributes` is added to `ProgressViewParameters` for additional customization

Extensions

- `Array.appending(_:)` and `Array.appending(contentsOf:)` method are added, that return `Array` with elements appended at the end
- `Array.prepending(_:)` and `Array.prepending(contentsOf:)` method are added, that return `Array` with elements appended at the beginning
- `View.getNestedSize(_:)` method is added, that returns `CGSize` of the nested `View`
- `View.eraseToAnyView` method is added, that erases `View` type
- `UIHostingController.overrideBehaviors(_:)` method is added, that overrides select behaviors
- `Publisher.assignWeak(to:on:)` method is added, that assigns each element from `Publisher` to a property of an object with a weak retain cycle

## [5.0.0(85)](https://github.com/VakhoKontridze/VCore/releases/tag/5.0.0) — 2023 10 08

General

- Minimum Swift language version is increased to `5.9`
- Minimum SDK version is increased to iOS 15.0, macOS 12.0, tvOS 15.0, and watchOS 8.0
- Previously deprecated symbols are removed

Views

- `TouchSensitiveContainer` is added that detects and reacts to touch down and touch up interactions
- `ResponderChainToolBar` can now be initialized with custom `CGSize`
- Responders in `ResponderChainToolBarManager` can now be initialized with custom `CGSize` and `ResponderChainToolBarUIModel`s
- `keyboardResponsivenessFirstResponderViewKeyboardSafeAreaMargin` is added to `FirstResponderViewUnObscuringUIViewController`
- `CarouselCollectionViewFlowLayout` is renamed to `CarouselUICollectionViewFlowLayout`
- `CoordinatingNavigationStack` is removed for more free-form composition. For more info, refer to "Coordinated Navigation" documentation.
- `ViewResettingContainer` is converted to `Observable`, and `ObservableObject`-based version is renamed to `ViewResettingContainerOO`
- `AlignedGridView` is renamed to `AlignedGridLayout`
- `AlignedGridLayout` now takes `VerticalAlignment` as a parameter

Models

- `CastingError` is added to represents failed casting
- `EnvironmentValues.safeAreaInsets` are added that retrieves safe areas from `UIApplication.shared.firstWindowInSingleSceneApp`
- `PointPixelMeasurement` is added, that represents points or pixels
- `AtomicNumber` and `LockedAtomicNumber` as introduced as generic abstractions of `AtomicInteger` and `LockedAtomicInteger`
- `delay` is added to `BasicAnimation`
- JSON request headers are renamed to JSON request header fields
- `EnvironmentValues.viewResetter` is added
- `ObservableContainer` is renamed to `ObservableContainerOO`, to reflect it's `ObservableObject` implementation

Services and Managers

- `KeychainService` is now `open`
- `DeviceOrientationObserver` and `DeviceOrientationObserverOO` are added that observe changes in device orientation

Services and Managers - Network Client

- `NetworkClient` is removed

Services and Managers - Presentation Host

- Presentation Host now handles keyboard responsiveness by offering `KeyboardResponsivenessStrategy`
- Presentation Host can now present modals, if `isPresented` is set to `true` during the `State` initialization
- `presentationHostGeometryReaderSize` and `presentationHostGeometryReaderSafeAreaInsets` values are added to Presentation Host's environment for accurately reading modal's size and safe area insets without `UIScreen.main`

Services and Managers - JSON Encoder Service

- `JSONEncoderService` is removed, and is replaced with extensions methods for `JSONEncoder`
- `JSONDecoderService.data(any:options:)` is replaced with `JSONEncoder.encodeAnyToData(_:optionsAnyToData:)`
- `JSONDecoderService.data(data:encodable:)` is removed
- `JSONDecoderService.json(encodable:optionsDataToJSON:)` is replaced with `JSONEncoder.encodeObjectToJSON(_:optionsDataToJSONObject:decoderDataToJSON:)`
- `JSONDecoderService.jsonArray(encodable:optionsDataToJSON:)` is replaced with `JSONEncoder.encodeObjectToJSONArray(_:optionsDataToJSONObject:decoderDataToJSONArray:)`

Services and Managers - JSON Decoder Service

- `JSONDecoderService` is removed, and is replaced with extensions methods for `JSONDecoder`
- `JSONDecoderService.json(data:options:)` is replaced with `JSONDecoder.decodeJSONFromData(_:optionsDataToJSONObject:)`
- `JSONDecoderService.jsonArray(data:options:)` is replaced with `JSONDecoder.decodeJSONArrayFromData(_:optionsDataToJSONObject:)`
- `JSONDecoderService.decodable(data)` is removed
- `JSONDecoderService.decodable(json:options:)` is replaced with `JSONDecoder.decodeObjectFromJSON(_:optionsJSONToData:)`
- `JSONDecoderService.decodable(jsonArray:options:)` is replaced with `JSONDecoder.decodeObjectFromJSONArray(_:optionsJSONArrayToData:)`

Helpers - Architectural Pattern Helpers

- `VAlertPresentable` is removed
- `ConfirmationDialogPresentable` is removed
- `ProgressViewPresentable` is removed
- `NavigationStackCoordinable` is removed

Extensions

- `Collection.firstIndexAndElement(ofType:where:)` and `Collection.lastIndexAndElement(ofType:where:)` methods are added, that return first or last index and element of `Collection` of the given type
- `View.getWindow(_:)` method is added that retrieves `UIWindow` from `View`
- `View.getFrame(in:_:)` method is added that retrieves frame from `View`
- `View.getBounds(of:_:)` method is added that retrieves bounds from `View`
- `View.getSafeAreaInsets(_:)` method is added that retrieves `EdgeInsets` from `View`
- `View.getInterfaceOrientation(_:)` method is added that retrieves `UIInterfaceOrientation` from `View`
- `UIApplication.sendResignFirstResponderAction` method is added
- `Bool.toggled` method is added that returns `Bool` with a toggled value
- Several `String` extensions are now exposed to `StringProtocol`
- `Data.nonEmpty` property is added, that returns non-empty `Data`, or `nil`
- `URLRequest.addHTTPHeaderFields(_:)`, `URLRequest.addHTTPHeaderFields(json:)`, and `URLRequest.addHTTPHeaderFields(object:)` methods are added, that add values to header fields
- `URL.init(string:pathParameters:queryParameters:)` method is added, that initializes `URL` with `String`, path parameters, and query parameters
- `CGSize.scaledUp(withConstant:)`, `CGSize.scaledDown(withConstant:)`, `CGSize.scaledUp(withMultiplier:)`, and `CGSize.scaledDown(withMultiplier:)` methods, alongside their mutator counterparts, are added for scaling `CGSize`
-  `CGPoint.movedLeft(withValue:)`, `CGPoint.movedRight(withValue:)`, `CGPoint.movedUp(withValue:)`, and `CGPoint.movedDown(withValue:)` methods, alongside their mutator counterparts, are added for scaling `CGSize`
- `CGSize.minDimension` and `CGSize.maxDimension` methods are added that return minimum or maximum of width and height
- `Binding.unwrappedBinding(default:)` method is added that wraps `Optional` `Binding` with a default value
- `View.onTouchInteraction(perform:)` method is added that performs action when `View` detects touch down or touch up interactions
- `DragGesture.Value.velocity(inRelationTo:)` method is removed, as it's obsoleted by native `velocity` property
- `Array.reverse(_:)` is added to complement `Array.reversed(_:)`
- `View.safeAreaPaddings(edges:insets:)` method is added, that adds safe area padding to `View`
- `Sequence.min(by:)` and `Sequence.max(by:)` methods are added that return minimum and maximum elements of the `Sequence` using a `KeyPath`

API

- `VCoreLocalizationProvider` is overhauled, and `VCoreHumanReadableLocalizationProvider` is removed

## [4.11.0(84)](https://github.com/VakhoKontridze/VCore/releases/tag/4.11.0) — 2023 07 17

General

- UI Models are re-structured and no longer depend on sub UI models

Views

- `GradientLayerUIView` is added, that automatically resizes `CAGradientLayer` to it's `bounds`
- `FetchDelegatingCompletionImage` is added, as a completion-based equivalent of `FetchDelegatingAsyncImage`

Models

- `class`-based `LockedAtomicInteger` is added

Services and Managers

- `LocalizationKeyProvider` is added, that allows for convenient localization by providing a localization key

Extensions

- `Range.init(lower:upper:)` and `ClosedRange.init(lower:upper:)` initializers are added
- `Collection.containsAnyItem(fromCollection:)` method is added, that indicates if `Collection` contains any item from other `Collection`
- `Array.prepend(_:)` and `Array.prepend(contentsOf:)` methods are added, that prepend element of sequence of elements at the beginning of the `Array`
- `UIDevice.safeAreaInsets` no longer returns an `Optional`

## [4.10.0(83)](https://github.com/VakhoKontridze/VCore/releases/tag/4.10.0) — 2023 06 01

General

- More Mac Catalyst support is added

Views

- `ResponderChainToolBar`, alongside with `ResponderChainToolBarManager` is added, that handles focus navigation in the responder chain
- `View.responderChainToolBar(focus:)` method is added that manages focus navigation in the responder chain
- Several `InnerShadowUIView` members now have `public`/`open` access level

Extensions

- `Array.binaryAppend(_:by:)` method is added that inserts elements in appropriate place
- `Array.asyncSorted(by:)` and `Array.asyncSort(by:)` methods are added that asynchronously sorts an `Array`
- `Collection.firstElement(ofType:where:)` and `Collection.lastElement(ofType:where:)` methods are added
- `Collection.firstIndex(ofType:where:)` and `Collection.lastIndex(ofType:where:)` methods are added
- `Collection.lastIndex(ofType:where:)` and `Collection.lastIndex(ofType:where:)` methods are added
- `BidirectionalCollection.lastIndexAndElement(where:)` method is added that complements similar method that seeks first index and element
- `CaseIterable.aCase(offseteBy:)` method is added that returns a `case` with specified distance from the current `case`. `CaseIterable.previousCase` and `CaseIterable.nextCase` properties are also added.
- Another `Task.sleep(seconds:)` method is added that takes `TimeInterval` as a parameter
- `Color.init?(hex:)` method is added that creates `Color` from a hex `UInt64` or `String`
- `UIColor.init?(hex:)` and `UIColor.init?(displayP3Hex:)` methods is added that creates `UIColor` from a hex `UInt64` or `String`
- `Array.subscript(safe:)` now supports `Collection`

## [4.9.2(82)](https://github.com/VakhoKontridze/VCore/releases/tag/4.9.2) — 2023 05 01

Other

- Platform-specific compilation errors are fixed

## [4.9.1(81)](https://github.com/VakhoKontridze/VCore/releases/tag/4.9.1) — 2023 05 01

Extensions

- Issue with `View.safeAreaMargins(edges:)` method messing with `View` identity is fixed

## [4.9.0(80)](https://github.com/VakhoKontridze/VCore/releases/tag/4.9.0) — 2023 05 01

Views

- `ViewResetter` is now a callable objects

Services and Managers

- `PresentationHost` now queues simultaneous presentations, and presents them once current modal is dismissed

Extensions

- `View.decorateModal(_:)` method is added that extracts modal's superview and `UITransitionView` for customization
- `View.customDismissAction(_:)` method is added that allows injection of custom dismiss action
- `Image.init?(systemName:weight:)` initializer is added
- `Collection.randomElements(_:)` method is added that returns random elements up to specified count.

Extra - File Templates

- Xcode templates are revised to allow for better naming

## [4.8.4(79)](https://github.com/VakhoKontridze/VCore/releases/tag/4.8.4) — 2023 04 24

Views

- Crash when using UIKit/AppKit base buttons with some configurations is fixed

## [4.8.3(78)](https://github.com/VakhoKontridze/VCore/releases/tag/4.8.3) — 2023 04 20

Other

- Platform-specific compilation errors are fixed

## [4.8.2(77)](https://github.com/VakhoKontridze/VCore/releases/tag/4.8.2) — 2023 04 17

Views

- Issue with large header labels overlapping over content in `PlainDisclosureGroup` is fixed

## [4.8.1(76)](https://github.com/VakhoKontridze/VCore/releases/tag/4.8.1) — 2023 04 15

Services and managers

- Issue of `PresentationHost` breaking modal frames when presented from `UIHostingController` is fixed

## [4.8.0(75)](https://github.com/VakhoKontridze/VCore/releases/tag/4.8.0) — 2023 04 13

General

- Package now partially supports Mac Catalyst

Models

- `EdgeInsets_LeadingTrailingTopBottom` can now be initialized with `EdgeInsets` and `UIEdgeInsets`

Extensions

- `View.onSimultaneousTapGesture(count:perform:)` method is added

## [4.7.0(74)](https://github.com/VakhoKontridze/VCore/releases/tag/4.7.0) — 2023 04 09

General

- Minimum Swift language version is increased to `5.8`

Views

- `SwiftUIBaseButton` is renamed to `SwiftUIGestureBaseButton`
- `SwiftUIGestureBaseButton` now supports macOS
- Completely new, `Button`-backed `SwiftUIBaseButton` is added
- `FetchDelegatingAsyncImage` is added that allows you to write custom fetch function
- `PlainDisclosureGroup` now supports macOS
- `possible` is added to `GestureBaseButtonGestureState`, and some `case`s are renamed
- `HOrVStack` is renamed to `HVStack`

Models

- `GenericStateAndModel_DeselectedSelectedPressedDisabled` and it's sub-groups are added
- `KeychainStorage` now behaves similar to native `AppStore`, in that it doesn't persist a value unless read to. Thus, reducing data corruption from key reuse in two different instances.
- `RectCorner` is added as a multi-platform alternative to `UIRectCorner`
- `KeychainStorage` property wrapper no longer requires enclosing `class` to conform to `ObservableObject`
- `projectedValue` is added to `Clamped` property wrapper
- `projectedValue` is added to `OldValueCache` property wrapper
- `reversed` method is added to layout directions that returns reversed dimension
- `alignment` and `edge` are added to layout directions
- `axis` is added to `LayoutDirectionOmni`
- `withReversedLeftAndRightCorners(_:)` method is added to `RectCorner` that reversed left and right corners if condition is met

Services and managers

- `PresentationHost` is brought from [VComponents](https://github.com/VakhoKontridze/VComponents)

Extensions

- `Image.init(data:)` initializer is added
- `View.shadow(parameters:)` method is added
- `CGPoint.withReversedCoordinates(_:)` method is added
- `View.cornerRadius(_,corners:)` method is added for `RectCorner` model
- `View.modifier(_:)` method is added that applies a block modifier to a `View`
- `View.readSize(onChange:)` is renamed to `View.onSizeChange(perform:)`

Other

- Demo app is removed as it served no purpose
- `UILabel.lineBreakStrategy` is now placed under tvOS 14 API availability check

## [4.6.1(73)](https://github.com/VakhoKontridze/VCore/releases/tag/4.6.1) — 2023 03 09

Other

- Platform-specific compilation errors are fixed

## [4.6.0(72)](https://github.com/VakhoKontridze/VCore/releases/tag/4.6.0) — 2023 03 09

Views

- `HOrVstack` is added that toggles between `HStack` and `VStack`

Models

- `OldValueCache` property wrapper is added that stores value and caches old value
- `Clamped` property wrapper now conforms to `DynamicProperty`
- `stackView(alignmentHor:alignmentVer:spacing:content:)` method is added to `LayoutDirectionOmni`
- `TextLineType` and `TextLineLimitType` are now exposed to APIs below iOS 16.0, macOS 13.0, tvOS 16.0, and watchOS 9.0

Extensions

- `View.blocksHitTesting(_:)` method is added, that overlays `Rectangle`, blocking interactions
- `UIApplication.firstWindow(activationStates:where)` method is added that returns first `UIWindow` that satisfies the predicate
- `UIApplication.rootWindow`, `UIApplication.rootViewController`, and `UIApplication.rootView` are deprecated in favor of `UIApplication.firstWindowInSingleSceneApp`
- `UIApplication.activeWindow`, `UIApplication.activeViewController`, and `UIApplication.activeView` are deprecated in favor of `UIApplication.keyActiveWindowInSingleSceneApp`
- `UIApplication.keyWindowInSingleSceneApp` is added
- `UIApplication.topMostViewController` and `UIApplication.topMostView` are deprecated in favor of `UIApplication.topMostViewController(inWindow:)`

## [4.5.0(71)](https://github.com/VakhoKontridze/VCore/releases/tag/4.5.0) — 2023 03 03

Views

- `AlignedGridView` is added, that horizontally justifies elements
- Another initializer it added to `ViewResettingContainer` that passes `ViewResetter` to content closure

Models

- `Clamped` property wrapper is added that clamps a number to a range
- `LayoutDirectionOmni`, `LayoutDirectionHorizontal`, and `LayoutDirectionVertical` are added

Extensions

- `Collection.allMatch(_:)` method is added that matches pairs with predicate
- `CGSize.withReversedDimensions` and `CGSize.withReversedDimensions(if:)` methods are added
- `Array.reversed(if:)` method is added that reverses elements on a condition
- `Numeric.withOppositeSign` and `Numeric.withOppositeSign(if:)` methods are added
- `Range.reversedArray(if:)` and `ClosedRange.reversedArray(if:)` methods are added returns `Array` with reversed elements on a condition
- `clamp` and `clamped` methods now support `BinaryInteger`
- Half-open range clamped methods are restricted to `BinaryInteger`s

## [4.4.1(70)](https://github.com/VakhoKontridze/VCore/releases/tag/4.4.1) — 2023 02 10

Services and Managers

- `LocalizationManager` will stop giving warnings about "Base" localization

## [4.4.0(69)](https://github.com/VakhoKontridze/VCore/releases/tag/4.4.0) — 2023 02 08

Views

- `ViewResettingContainer` is added that allows for view reset on demand

Models

- `ObservableContainer` now has an `open` access level

Services and Managers

- `LocalizationService` is removed from `Extra`, and added to package as `LocalizationManager`
- `MultiPartFormDataBuilder` is renamed to `MultipartFormDataBuilder` 

Extensions

- `String.localized(tableName:bundle:value:comment)` method is added
- `Locale.displayName(forKey:)` method is added
- `Locale.isEquivalent(to:)` method is added
- `Optional` comparison methods are added
- `UIImage.compressed(quality:)` is renamed to `UIImage.jpegCompressed(quality:)`
- `Array.compactMapNonEmpty(_:)` and `Array.compactMapNonNilNonEmpty(_:)` are removed due to ambiguous API

Global Functions

- `VCoreLogWarning(_:file:line:function)` method is added
- `VCoreLog(_:file:line:function)` is renamed to `VCoreLogError(_:file:line:function)`

API

- `VCoreLocalizationService` is renamed to `VCoreLocalizationManager`

Documentation

- Swift style guide is added

Other

- Platform-specific compilation errors are fixed

## [4.3.0(68)](https://github.com/VakhoKontridze/VCore/releases/tag/4.3.0) — 2022 12 28

Models

- `setValue(to:)` is added to `AtomicContainer`

Services and Managers

- `MultiPartFormDataBuilder` API is updated, and boundary can be changed
- `KeychainServiceConfiguration` is added to allow modification of queries in `KeychainService`
- `class` subscripts in `KeychainService` are replaced with instance ones
- Methods in `JSONEncoderService`, `JSONDecoderService`, and `NetworkClient` now take `JSONSerialization.ReadingOptions` and `JSONSerialization.WritingOptions` as parameters

Extensions

- `Array.firstInstanceOfType(_:)` method is added
- `Array.lastInstanceOfType(_:)` method is added
- `Calendar` parameters is added to `Date.age`
- `Calendar` parameters is added to `Date.component(_:)`
- `Calendar` parameters is added to `Date.components(_:)`
- `View.onFirstAppear(didAppear:perform)` is renamed to `View.onFirstAppear(_:perform)`
- `View.standardNavigationTitle(_:)` is renamed to `View.inlineNavigationTitle(_:)` 

## [4.2.1(67)](https://github.com/VakhoKontridze/VCore/releases/tag/4.2.1) — 2022 12 15

Other

- `UILabel.lineBreakStrategy` is now placed under iOS 14 API availability check

## [4.2.0(66)](https://github.com/VakhoKontridze/VCore/releases/tag/4.2.0) — 2022 10 29

General

- macOS 13.0 support is added

## [4.1.0(65)](https://github.com/VakhoKontridze/VCore/releases/tag/4.1.0) — 2022 10 02

Views

- `SecurableTextField` now takes `Text` as placeholder
- `ProgressViewParameters` now causes `View` to ignore interaction, instead of disabling it

Models

- Underlying type `_textLineType` in TextLineType is no longer `public`. Instead, it's being replaced by `textAlignment` and `textLineLimitType`.

Helpers - Architectural Pattern Helpers

- `isInteractionDisabled` no longer has a default value in `ProgressViewParameters`

## [4.0.1(64)](https://github.com/VakhoKontridze/VCore/releases/tag/4.0.1) — 2022 09 15

Services and Managers

- Issue with `Data` being empty in `NetworkResponseProcessor.response(_:_:)` when calling `noData(from:)` in `NetworkClient` is fixed

## [4.0.0(63)](https://github.com/VakhoKontridze/VCore/releases/tag/4.0.0) — 2022 09 14

General

- Minimum Swift language version is increased to `5.7`
- Previously deprecated symbols are removed

Views

- `CapsuleUIView` and `CapsuleUIImageView` will now round corners based on width, if width is less than height

Models

- `ObservableContainer` is added
- `AtomicContainer` is added
- `AtomicInteger` is now an `actor`
- `AtomicInteger` now contains many methods for incrementation and decrementation
- `TextLineType` and `TextLineLimitType` are added
- `horizontalAverage` and `verticalAverage` are added to `EdgeInset`s
- `horizontal` is renamed to `horizontalSum` in `EdgeInsets_LeadingTrailingTopBottom`
- `vertical` is renamed to `verticalSum` in `EdgeInsets_LeadingTrailingTopBottom`

Services and Managers

- `status` is added to `NetworkReachabilityService`
- `KeychainService` API is changed from `Result` types to throwing methods
- `SessionManager` is now an `actor`
- `error(_:)` is removed from `NetworkErrorProcessor`
- `JSONEncoderService` and `JSONDecoderService` now have instance-based APIs

Helpers - Architectural Pattern Helpers

- `CoordinatingNavigationStack` is added for SwiftUI
- `AlertPresentable` is added for SwiftUI
- `ConfirmationDialogPresentable` is added for SwiftUI
- `ProgressViewPresentable` is added for SwiftUI
- SwiftUI `VIPER` documentation and demo is added
- `UITableViewDequeueable` is renamed to `ConfigurableUITableViewCell`
- `ConfigurableUITableViewCell.dequeueID` is renamed to `ConfigurableUITableViewCell.reuseID`
- `UICollectionViewDequeueable` is renamed to `ConfigurableUICollectionViewCell`
- `ConfigurableUICollectionViewCell.dequeueID` is renamed to `ConfigurableUICollectionViewCell.reuseID`

Extensions

- `NavigationPath.append(contentsOf:)` method is added
- `NavigationPath.removeAll` method is added
- `SwiftUIFirstAppearLifecycleManager` is removed
- `CALayerCornerCurve` parameter is added to `UIView.roundCornersAndApplyShadow(cornerRadius:color:radius:offset)`
- `View.fitToAspect(_:contentMode)` method is added
- `View.shadow(color:radius:offset)` method is added

Global Functions

- `VCoreLog(_:)` is added that logs errors throws by objects, such as `NetworkClient`, `KeychainService`, `JSONEncoderService`, and `JSONDecoderService`

API

- `keychainServiceErrorDescription(_:)` is added to `VCoreLocalizationProvider`

Extra - File Templates

- Package now includes templates for SwiftUI

Other

- `Error`s are now `struct`s, backed by `ErrorCode` enumerations

## [3.20.2(62)](https://github.com/VakhoKontridze/VCore/releases/tag/3.20.2) — 2022 09 05

Extensions

- Issue with `UIApplication.rootWindow` returning `nil` on app launch is fixed

## [3.20.1(61)](https://github.com/VakhoKontridze/VCore/releases/tag/3.20.1) — 2022 08 24

Services and Managers

- `NetworkReachabilityService` not detecting network changes in some cases is fixed

## [3.20.0(60)](https://github.com/VakhoKontridze/VCore/releases/tag/3.20.0) — 2022 08 18

Views

- `CarouselCollectionViewFlowLayout` is added

## [3.19.1(59)](https://github.com/VakhoKontridze/VCore/releases/tag/3.19.1) — 2022 08 11

Extensions

- `UIDevice.hasNotch` is renamed to `UIDevice.hasNoPhysicalHomeButton`
- `View.onFirstAppear(perform:)` is renamed to `View.onFirstAppear(didAppear:perform)`

## [3.19.0(58)](https://github.com/VakhoKontridze/VCore/releases/tag/3.19.0) — 2022 08 05

Models

- `BasicAnimation.toCAMediaTimingFunction` is added
- `BasicAnimation.toUIViewAnimationOptions` is added

Helpers - Architectural Pattern Helpers

- `UIActionSheetViewable` is added

Extensions

- `Array.firstIndexAndElement(where:)` is expanded to `Collection`
- `UIView.removeSubviews` is renamed to `UIView.removeSubviewsFromSuperview`

## [3.18.4(57)](https://github.com/VakhoKontridze/VCore/releases/tag/3.18.4) — 2022 07 25

Views

- Retain cycle caused by `KeyboardResponsiveViewController` is fixed

Models

- Issues with `KeychainStorage` are fixed

## [3.18.3(56)](https://github.com/VakhoKontridze/VCore/releases/tag/3.18.3) — 2022 07 26

Models

- Issue with `clearUIColors` and `clearNSColors` initializers in `GenericStateModel_EnabledPressedDisabled` is fixed

## [3.18.2(55)](https://github.com/VakhoKontridze/VCore/releases/tag/3.18.2) — 2022 07 26

Helpers - Architectural Pattern Helpers

- Missing `public` modifier is added to extension method of `pop(count: Int, animated: Bool)` in `StandardNavigable`

## [3.18.1(54)](https://github.com/VakhoKontridze/VCore/releases/tag/3.18.1) — 2022 07 26

Views

- `CapsuleImageView` is renamed to `CapsuleUIImageView`

Helpers - Architectural Pattern Helpers

- Missing `public` modifier is added to default implementation of `pop(count: Int, animated: Bool)` method in `StandardNavigable`

## [3.18.0(53)](https://github.com/VakhoKontridze/VCore/releases/tag/3.18.0) — 2022 07 26

Views

- `CapsuleUIView` is added
- `CapsuleUIImageView` is added

Services and Managers - Network Client

- `NetworkError` is renamed to `NetworkClientError`

Helpers - Architectural Pattern Helpers

- `func pop(count: Int, animated: Bool)` is added to `StandardNavigable`

Extensions

- `UIStackView.removeArrangedSubviewsFromSuperview` is added

## [3.17.0(52)](https://github.com/VakhoKontridze/VCore/releases/tag/3.17.0) — 2022 07 23

Models

- `KeychainStorage` property wrapper is added

Services and Managers

- `KeychainService` is added

Helpers - Architectural Pattern Helpers

- `UIAlertParameters` now builds actions using `resultBuilder`

## [3.16.2(51)](https://github.com/VakhoKontridze/VCore/releases/tag/3.16.2) — 2022 07 21

Views

- `keyboardResponsivenessContainerView` property is added in `KeyboardResponsiveUIViewControllerOffsettingContainerByObscuredSubviewHeight`
- Issue with `KeyboardResponsiveUIViewController` offset-based animation, not considering pre-offsetted container is fixed

## [3.16.1(50)](https://github.com/VakhoKontridze/VCore/releases/tag/3.16.1) — 2022 07 19

Views

- Issues with `KeyboardResponsiveUIViewController` animations are fixed

Models

- `Double.convertDecimalBytes(to:)` is renamed to `Double.decimalBytesConverted(to:)`
- `Double.convertBinaryBytes(to:)` is renamed to `Double.binaryBytesConverted(to:)`

## [3.16.0(49)](https://github.com/VakhoKontridze/VCore/releases/tag/3.16.0) — 2022 07 15

Views

- `KeyboardResponsiveUIViewControllerOffsettingContainerByObscuredSubviewHeight` is added that handles keyboard notifications and calls `UIView.animateKeyboardResponsivenessByOffsettingContainerByObscuredSubviewHeight`

Models

- `DataUnit` `protocol` is added, alongside with `DecimalDataUnit` and `BinaryDataUnit`

Helpers

- `KeyPath`-based `UILayoutGuideType` `case` is replaced with closure-based one

Extensions

- `UIImage.sizeInKilobytes`, `UIImage.sizeInMegabytes`, `UIImage.sizeInKibibytes`, and `UIImage.sizeInMebibytes` properties are added

Other

- Platform-specific compilation errors are fixed

## [3.15.2(48)](https://github.com/VakhoKontridze/VCore/releases/tag/3.15.2) — 2022 07 14

Helpers

- Missing methods are added to `UIView` helper `NSLayoutConstraint` methods

## [3.15.1(47)](https://github.com/VakhoKontridze/VCore/releases/tag/3.15.1) — 2022 07 13

Other

- Compilation errors are fixed

## [3.15.0(46)](https://github.com/VakhoKontridze/VCore/releases/tag/3.15.0) — 2022 07 13

Views

- `InnerShadowUIView` is added
- `InteractivePoppingUINavigationController` is added
- `nonZeroAnimationDuration` is added to `SystemKeyboardInfo`
- `UIView.childFirstResponder` and `UIView.childFirstResponderView` properties are added
- Default `static` properties are exposed to public in `SystemKeyboardInfo`
- `LeftAlignedCollectionViewFlowLayout` is renamed to `LeftAlignedUICollectionViewFlowLayout`
- `CenterAlignedCollectionViewFlowLayout` is renamed to `CenterAlignedUICollectionViewFlowLayout`
- `RightAlignedCollectionViewFlowLayout` is renamed to `RightAlignedUICollectionViewFlowLayout`
- `KeyboardResponsiveViewController` is renamed to `KeyboardResponsiveUIViewController`
- `InfiniteScrollingTableView` is renamed to `InfiniteScrollingUITableView`
- `InfiniteScrollingCollectionView` is renamed to `InfiniteScrollingUICollectionView`
- `ScrollableView` is renamed to `ScrollableUIView`

Helpers

- `UIView` helper `NSLayoutConstraint` API is updated

Extensions

- `Double.rounded(fractions:)` and `Double.round(fractions:)` methods are added
- `String.diacriticInsensitiveString(locale:)` method is added
- `UIViewController.isRootViewController` and `UIViewController.isNonRootViewController` properties are added
- `NSLayoutConstraint.init(item:attribute:relatedBy:toItem:attribute:multiplier:constant:priority)` initializer is added

## [3.14.0(45)](https://github.com/VakhoKontridze/VCore/releases/tag/3.14.0) — 2022 07 12

Views

- `UIView` animation methods are added that support `KeyboardResponsiveViewController`
- `KeyboardResponsiveViewController.notifiesWhenKeyboardIsAlreadyShownOrHidden` is added
- `KeyboardResponsiveViewController.notifiesWhenViewControllerIsNotVisible` is added
- `KeyboardResponsiveViewController.keyboardIsShown` is exposed to public

Extensions

- `NSAttributedString.init(attributedStrings:)` initializer is added

## [3.13.2(44)](https://github.com/VakhoKontridze/VCore/releases/tag/3.13.2) — 2022 07 12

Extra - File Templates

- `UIColor`s in UIKit Xcode templates are no longer optional

## [3.13.1(43)](https://github.com/VakhoKontridze/VCore/releases/tag/3.13.1) — 2022 07 11

Extra - File Templates

- Routers in UIKit Xcode templates are fixed

## [3.13.0(42)](https://github.com/VakhoKontridze/VCore/releases/tag/3.13.0) — 2022 07 09

Views

- Several members in `SwiftUIBaseButtonState` and `UIKitBaseButtonState` are now marked as `public`

Extensions

- `UIView.addSubviews(_:)` and `UIView.removeSubviews` methods are added
- Issue with `UIStackView.addArrangedSubviews(_:)` is fixed
- `UIStackView.addArrangedSubviews(_:)` method is added that takes variadic `UIView`s

## [3.12.1(41)](https://github.com/VakhoKontridze/VCore/releases/tag/3.12.1) — 2022 07 07

Extensions

- Issue with `minimumScaleFactor` in `UILabel.configure(alignment:lineBreakMode:numberOfLines:minimumScaleFactor:color:font:)` is fixed

## [3.12.0(40)](https://github.com/VakhoKontridze/VCore/releases/tag/3.12.0) — 2022 07 07

Helpers

- `UIView` helper `NSLayoutConstraint` methods are added

## [3.11.0(39)](https://github.com/VakhoKontridze/VCore/releases/tag/3.11.0) — 2022 07 06

Extensions

- AppKit extensions are added, but only for supporting underlying SwiftUI types
- Several UIKit extension are expanded to macOS, and are move to `Core Frameworks` directory
- `Color.blend(_:ratio1:with:ratio2)` method is added
- `Color.lighten(by:)` and `NSColor.darken(by:)` methods are added
- `Color.rgbaValues` and `NSColor.rgbaComponents` properties are added
- `Color.isRGBAEqual(to:)` method is added
- `NSColor.blend(_:ratio1:with:ratio2)` method is added
- `NSColor.lighten(by:)` and `NSColor.darken(by:)` methods are added
- `NSColor.rgbaValues` and `NSColor.rgbaComponents` properties are added
- `NSColor.isRGBAEqual(to:)` method is added
- `NSFont.withBoldStyling` and `NSColor.withItalicStyling` properties are added

## [3.10.3(38)](https://github.com/VakhoKontridze/VCore/releases/tag/3.10.3) — 2022 07 04

Other

- Bug fixes and improvements

## [3.10.2(37)](https://github.com/VakhoKontridze/VCore/releases/tag/3.10.2) — 2022 07 04

Models

- `EdgeInsets`s are renamed to full names
- `GenericState`s and `GenericStateModel`s are renamed to full names

## [3.10.1(36)](https://github.com/VakhoKontridze/VCore/releases/tag/3.10.1) — 2022 07 04

Extensions

- Missing deprecated name for `UIViewController.dismissKeyboardOnOutsideTap` is added

## [3.10.0(35)](https://github.com/VakhoKontridze/VCore/releases/tag/3.10.0) — 2022 07 04

Views

- `LeftAlignedCollectionViewFlowLayout` is added
- `CenterAlignedCollectionViewFlowLayout` is added
- `RightAlignedCollectionViewFlowLayout` is added

Models

- `HashableEnumeration` and `StringRepresentableHashableEnumeration` are added
- `BasicAnimation` is added
- State models are now added for `GenericStateModel`s
- Various `GenericState`s' and `GenericStateModel`s are added
- `zero`, `clearColors`, `clearUIColors`, and `clearNSColors` factory properties are added to  `GenericStateModel`s

Services and Managers

- `isConnectedToNetwork` `NetworkReachabilityService` on watchOS is no longer optional. Property will be set to `false` on app launch.

Other

- Platform-specific compilation errors are fixed

## [3.9.2(34)](https://github.com/VakhoKontridze/VCore/releases/tag/3.9.2) — 2022 06 29

Extra - File Templates

- Missing Package import is added to `async` Gateway Xcode template

## [3.9.1(33)](https://github.com/VakhoKontridze/VCore/releases/tag/3.9.1) — 2022 06 29

Extra - Localization Service

- `LocalizationService` now reads locales directly from the `Bundle`
- `LocalizationService` no longer causes issues with default localization outside of non-English regions

## [3.9.0(32)](https://github.com/VakhoKontridze/VCore/releases/tag/3.9.0) — 2022 06 27

Extensions

- `View.safeAreaMarginInsets(edges:)` method is added

## [3.8.1(31)](https://github.com/VakhoKontridze/VCore/releases/tag/3.8.1) — 2022 06 25

Documentation

- Duplicate CLEAN Gateway documentation is removed

## [3.8.0(30)](https://github.com/VakhoKontridze/VCore/releases/tag/3.8.0) — 2022 06 25

Views

- `SecurableTextField` is added
- `PlainDisclosureGroup` is added

Extensions

- `Task.sleep(seconds:)` method is added
- `Sequence.grouped(by:)` method now takes a throwing closure

Global Functions

- `KeyPath` equality and comparison functions are extended to support up to `10` members

## [3.7.0(29)](https://github.com/VakhoKontridze/VCore/releases/tag/3.7.0) — 2022 06 20

Extensions

- `View.onFirstAppear(perform:)` method is added
- `View.navigationLink(isActive:destination:)` method is added that embeds invisible `NavigationLink` in the view hierarchy

Global Functions

- `KeyPath` equality and comparison functions are added, that equate and compare objects by up to six properties

Extra - File Templates

- `async` Gateway now contains a mock object for previews in SwiftUI

## [3.6.0(28)](https://github.com/VakhoKontridze/VCore/releases/tag/3.6.0) — 2022 06 17

Views

- Background colors of `contentView` in `ScrollableView` is now set to `UIColor.systemBackground`

Models

- `Models` folder is added
- `ModuleVersion` is added, that contains semantic version of major-minor-patch

Extensions

- `String.contains(_:)` method is added
- `String.contains(only:)` method is added

API

- `VCoreHumanReadableLocalizationProvider` is added, that automatically localized errors, and only exposes human-readable strings
- `DefaultVCoreLocalizationProvider` can now be initialized

Extra - File Templates

- Background colors of UIKit views are now set to `UIColor.systemBackground`
- Issue with method signature in completion-based Gateway is fixed

Other

- Missing demo app `.xcodeproj` file is now tracked

## [3.5.1(27)](https://github.com/VakhoKontridze/VCore/releases/tag/3.5.1) — 2022 06 15

Helpers - Architectural Pattern Helpers

- Issue with generic constraint in `StandardNavigable` is fixed

## [3.5.0(26)](https://github.com/VakhoKontridze/VCore/releases/tag/3.5.0) — 2022 06 15

Services and Managers

- `NetworkReachabilityService` now supports watchOS
- `NetworkReachabilityService` calling connection notification twice is fixed

Helpers

- `EdgeInsets`s now conform to `Hashable`
- `GenericStateModel` now conform to `Equatable, `Hashable`, and `Comparable`

Extensions

- `UIApplication.rootViewController` and `UIApplication.rootView` properties are added to complement `UIApplication.rootWindow`
- `UIRectCorner` is extended to support additional corners

Extra - File Templates

- Templates now implement existential `any`

## [3.4.0(25)](https://github.com/VakhoKontridze/VCore/releases/tag/3.4.0) — 2022 06 11

Helpers

- `KVInitializableEnumeration` is renamed to `KeyPathInitializableEnumeration`

Helpers - Architectural Pattern Helpers

- `UIAlertViewModel` has a new API that supports many buttons with state and style
- `UIActivityIndicatorViewable` now has a default implementation for `UIView`

Extensions

- `String.removing(_:)` methods now support `CharacterSet` `Array`s
- `String.keeping(only:)` methods now support `CharacterSet` `Array`s
- `Set.toggling(_:)` method is added to complement `Set.toggle(_:)`
- `Array.compactMapNonEmpty(_:)` is renamed to `compactMapNonNilNonEmpty`
- `CharacterSet.unified` property is added
- `Calendar.numberOfDaysInMonth(year:month:)` method is added
- `SizeConfiguration` is renamed to `MinIdealMaxSizes`
- App info properties are moved from `UIApplication` to `Bundle`, and support is added for all platforms
- `UIView.withTranslatesAutoresizingMaskIntoConstraints(_:)` method is added

Other

- Several `let` declarations are now mutable

## [3.3.1(24)](https://github.com/VakhoKontridze/VCore/releases/tag/3.3.1) — 2022 06 08

Helpers

- Description of error thrown by `get` method in `ResultNoFailure` is fixed

## [3.3.0(23)](https://github.com/VakhoKontridze/VCore/releases/tag/3.3.0) — 2022 06 08

Helpers

- Custom `Result` types now contain `map`/`mapError`, `flatMap`/`flatMapError`, and `get` methods
- Custom `Result` types now conform to `Equatable`

## [3.2.0(22)](https://github.com/VakhoKontridze/VCore/releases/tag/3.2.0) — 2022 05 26

Views

- `SwiftUIBaseButton` API is updated and old `init`s are deprecated

Extensions

- `Sequence.count(where:)` method is added

## [3.1.1(21)](https://github.com/VakhoKontridze/VCore/releases/tag/3.1.1) — 2022 05 21

Services and Managers

- Issue with `AnyMultiPartFormDataFile` rename warning is fixed

## [3.1.0(20)](https://github.com/VakhoKontridze/VCore/releases/tag/3.1.0) — 2022 05 20

Views

- Issue with accessing `SwiftUIBaseButton` in SwiftUI is fixed

Services and Managers

- `AnyMultiPartFormFile` is renamed to `AnyMultiPartFormDataFile`

Extensions

- `View.bindToModalContext(_:)` method is added
- `OptionSet.elements` property is added
- Issue with accessing `cornerRadius` method in SwiftUI is fixed

## [3.0.2(19)](https://github.com/VakhoKontridze/VCore/releases/tag/3.0.2) — 2022 05 17

Views

- Public initializers are added to `SystemKeyboardInfo`

## [3.0.1(18)](https://github.com/VakhoKontridze/VCore/releases/tag/3.0.1) — 2022 05 17

Other

- Missing `public` access modifiers are added

## [3.0.0(17)](https://github.com/VakhoKontridze/VCore/releases/tag/3.0.0) — 2022 05 17

General

- Framework is migrated from `XCFramework` to Swift Package
- Minimum Swift language version is increased to `5.6`
- Package now partially supports macOS 10.15, tvOS 13.0, and watchOS 6.0
- Previously deprecated symbols are removed

Services and Managers

- `MultiPartFormDataBuilder` no longer throws errors

Services and Managers - Network Client

- Requests methods with completion and result types are added
- JSON request headers are added

Helpers

- `EdgeInsets` objects now support SwiftUI's `.padding(...)` modifiers
- `JSONTypeCasts` now support `Character`
- Issue when casting `Float` to `Double` in `JSONTypeCasts` is fixed
 
Extensions

- `width` parameter can now be passed to `UILabel.multiLineHeight` method
- `FloatingPoint.bound(in:step:)` is renamed to `clamp`
- `NSObject.nsObjectName` is deprecated in favor of native `String(describing:)` method
- Various extensions are added

API

- `VCoreLocalizationService` is added, that supports localization within the Package

Extra - Localization Service

- `LocalizationService` now supports language switching from the system settings

Other

- Framework is now partially covered with unit tests

## [2.3.0(16)](https://github.com/VakhoKontridze/VCore/releases/tag/2.3.0) — 2022 02 25

Views

- `ScrollableView` is added

Helpers - Architectural Pattern Helpers

- `animated` and `completion` parameters are added to methods in `StandardNavigable`

Extensions

- `Optional.let(_:)` method is deprecated in favor of native `Optional.map(_:)` and `Optional.flatMap(_:)`

## [2.2.1(15)](https://github.com/VakhoKontridze/VCore/releases/tag/2.2.1) — 2022 02 14

Views

- State logic in `UIKitBaseButton` documentation is updated

Helpers - Architectural Pattern Helpers

- Typo in `UIActivityIndicatorViewable` methods are fixed

Extra - File Templates

- `UITableViewCell` and `UICollectionViewCell` background colors are now set directly to cell, and not to `contentView`
- `with` argument label is added to `Gateway.fetch(_:completion:)`

## [2.2.0(14)](https://github.com/VakhoKontridze/VCore/releases/tag/2.2.0) — 2022 01 07

Extensions

- Issues with `FloatingPoint.fixedInRange(_:step:)` methods are fixed
- Issues with conditional `View` function `if` are fixed
- `minimumScaleFactor` parameter is added to `UILabel` configuration method and initializer
- `FloatingPoint.fixedInRange(_:step:)` function is renamed to `bound` 

Extra - File Templates

- `UIView` (Dynamic Model) templates now have a default parameter value for model in initializers

## [2.1.1(13)](https://github.com/VakhoKontridze/VCore/releases/tag/2.1.1) — 2022 01 04

Views

- `isEnabled` is added to `UIKitBaseButton` to replace `isUserInteractionEnabled`

## [2.1.0(12)](https://github.com/VakhoKontridze/VCore/releases/tag/2.1.0) — 2022 01 01

Services and Managers - Network Client

- `NetworkProcessor` is renamed to `NetworkResponseProcessor`

Helpers - Architectural Pattern Helpers

- `UITableViewDataSourceable.tableViewCellDequeueID(section:row:)` method is deprecated
- `UICollectionViewDataSourceable.collectionViewCellDequeueID(section:row:)` method is deprecated
- `dequeueID` parameter in `dequeueAndConfigureReusableCell(parameter:)` and `dequeueAndConfigureReusableCell(indexPath:parameter:)` methods are deprecated

Extensions

- `KeyPath` sort method `Sequence.sort(by:)` is added
- Conditional and `KeyPath` grouping methods `Sequence.grouped(by:)` are added

Extra - File Templates

- `UIViewController` `Factory` is fixed
- `with` parameter labels are removed from configuration methods

## [2.0.2(11)](https://github.com/VakhoKontridze/VCore/releases/tag/2.0.2) — 2021 12 29

Extra - File Templates

- Issues with `UITableViewCellDataSourceable` methods are fixed

## [2.0.1(10)](https://github.com/VakhoKontridze/VCore/releases/tag/2.0.1) — 2021 12 29

Extra - File Templates

- `UITableViewCell` initializer is fixed

## [2.0.0(9)](https://github.com/VakhoKontridze/VCore/releases/tag/2.0.0) — 2021 12 28

General

- Minimum SDK version is decreased to iOS 13.0
- Previously deprecated symbols are removed

Views

- `UIKitBaseButton` and `SwiftUIBaseButton` are added
- `KeyboardResponsiveViewController` are added
- `InfiniteScrollingCollectionView` are added

Services and Managers

- `MultiPartFormDataBuilder` is added

Services and Managers - Network Client

- `NetworkService` is renamed to `NetworkClient`
- `NetworkClient` now supports async/await
- `NetworkServicePostProcessor` is renamed to `NetworkProcessor`
- Several cases are added to `NetworkError`
- `NetworkError.incompleteEntity` is renamed to `NetworkError.invalidData`

Helpers

- `EdgeInsets` objects now support insetting and addition/subtraction
- `VCoreErrorInfo` is removed

Helpers - Architectural Pattern Helpers

- `UITableView` and `UICollectionView` dequeue and configure methods no longer crash if a cell identifier is not registered

Extensions

- Default parameters are added to `UIStackView` configuration method and initializer
- Various extensions are added

## [1.4.0(8)](https://github.com/VakhoKontridze/VCore/releases/tag/1.4.0) — 2021 11 09

Extensions

- `UIView.roundCorners(_:by:)` now takes `CALayerCornerCurve` as parameter
- `UIScreen.displayCornerRadius` property is added

## [1.3.0(7)](https://github.com/VakhoKontridze/VCore/releases/tag/1.3.0) — 2021 11 09

Extensions

- `UIViewController.withTabBarItem(_:)` method is added

## [1.2.0(6)](https://github.com/VakhoKontridze/VCore/releases/tag/1.2.0) — 2021 11 08

Helpers

- Custom `EdgeInset` objects are added
- Generic `GenericStateModel` objects are added

Helpers - Architectural Pattern Helpers

- `StandardNavigatable` is renamed to `StandardNavigable`

Extensions

- `UILabel.singleLineNaturalHeightConstant` property is renamed to `singleLineHeight`
- `UITableView.removeExtraSeparators` and `UITableView.removeExtraAndLastSeparators` are deprecated, as they have no effect
- `UIScreen.rootView` are deprecated in favor of `UIApplication.AppRootWindow` file under `Extra`
- `UIScreen.safeAreaInsets` are deprecated
- Various extensions are added

Extra

- Package now contains additional files under `Extra`
- `LocalizationService` is added to `Extra`
- Xcode Templates are added to `Extra`

## [1.1.0(5)](https://github.com/VakhoKontridze/VCore/releases/tag/1.1.0) — 2021 10 30

Services and Managers - Network Service

- `NetworkService` now supports initialization and post-processing delegation
- `NetworkService.shared` is deprecated
- `NetworkService`, `JSONEncoderService`, and `JSONDecoderService` now return `Error` instead of subsequent error types
- `NetworkSessionManager` is renamed to `SessionManager`

## [1.0.3(4)](https://github.com/VakhoKontridze/VCore/releases/tag/1.0.3) — 2021 10 25

Helpers - Architectural Pattern Helpers

- `ViewModel.uiAlertController` property can now be accessed to create a `UIAlertController`

## [1.0.2(3)](https://github.com/VakhoKontridze/VCore/releases/tag/1.0.2) — 2021 10 08

Helpers - Architectural Pattern Helpers

- `UICollectionViewDataSourceable` and `UITableViewDataSourceable` APIs are updated

## [1.0.1(2)](https://github.com/VakhoKontridze/VCore/releases/tag/1.0.1) — 2021 10 07

Models - Custom Results

- `Result` enums are now marked as `frozen`

## [1.0.0(1)](https://github.com/VakhoKontridze/VCore/releases/tag/1.0.0) — 2021 10 07

Initial release
