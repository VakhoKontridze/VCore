# Research: Tests Session

Static reading only. No build or test was run. Paths are relative to `Sources/VCore` (S) or `Tests/VCoreTests` (T) unless absolute. Line numbers are from the current tree.

## Gaps

Format: `path:line -- subject -- behaviors -- how built -- priority`. `[extract]` marks logic reachable only through a view, framework object, or private member.

#### Priority A

- S/Core/Extensions/Concurrency/Task Group/TaskGroup+WithTimeout.swift:39 -- `withTimeout`, `WithTimeoutError` -- returns the operation's value when it finishes first; throws `.timeout` when the operation never finishes; throws the custom `timeoutError` when given; maps `URLError.cancelled` to `CancellationError`; cancels the losing child -- init over `HeldOperation` (T/Core/Utilities/HeldOperation.swift) with a millisecond timeout -- A
- S/Core/Utilities/Multipart Form Data Builder/MultipartFormDataBuilder.swift:73,86,100, +JSONBuilder.swift:23, +FileBuilder.swift:23 -- body building -- nested dictionary and array keys render `a[b]` and `a[0]`; Bool, Int, Double, Float values render as text; closing boundary is last; file part carries `Content-Disposition` filename and `Content-Type`; nil file and nil data are skipped; an array of files yields one part each -- fixed boundary, assert bytes; use single-key dictionaries, as dictionary order is not stable; replaces the network test in T/Tests/Core/Utilities/Multipart Form Data Builder -- A
- S/Core/Utilities/Data State/DataState.swift:59,82,106 -- `success`, `mutate`, `aggregate` -- `mutate` returns nil when not success and writes through when success; `aggregate` picks failure over loading over idle over a success tuple; the unreachable branch -- value init -- A
- S/Core/Utilities/Data State/AggregateError.swift:22,35 -- `joinedAsParagraph` through `init(_:)` -- one message gets no added period; several get a period unless they end in `.`, `!`, or `?`; whitespace is trimmed; empty messages are dropped; equality is by description -- table over message lists -- A
- S/Core/Utilities/Data State/QueryDataStateLoader.swift:69,141,180,187 -- sync and async `fetch`, `reset` -- cached fast path skips `.loading`; refresh keeps the shown value while loading; failure on refresh keeps the value; a superseded result is dropped by token; `onError` fires once; `reset` returns to `.idle`; async cancellation returns to `.idle` -- a held-operation fake plus `Task.settle()` (T/Core/Utilities/Task+Settle.swift) -- A
- S/Core/Utilities/Data State/FetchDataState.swift:28,104 -- `fetchDataState` (both overloads) -- success stores the value; cached short-circuit skips the operation; refresh failure keeps the shown value; cancellation restores `.idle` only if `.loading`; `URLError.cancelled` maps to `CancellationError`; keyed overload keeps one state per key -- extend `FetchDataStateTests` -- A
- S/Core/Utilities/Managed Tasks/CachedManagedTask.swift:24,28,51 and CachedKeyedManagedTask.swift:28,31,37,61,73,91 -- no tests at all -- `run` caches the first result and reuses it; concurrent `run` shares one operation; `seed` only fills an empty cache; `reset(clearCache:)` and `resetAll` clear and cancel; `value(key:)` and `values` read the cache; a cancelled run is not cached -- `HeldOperation`, as `ManagedTaskTests` does -- A
- S/Data/Repositories/Image Repository/DefaultImageRepository.swift:219,337,386 -- fetch branch tree (one threading test exists) -- `useCache` reads memory then disk; `reloadIgnoringCache` skips both; `returnCacheDataDontLoad` throws `imageNotInCache` on a miss; a disk hit is promoted to memory; the resized path caches the original per `imageVariantCachingPolicy`; `progressCacheStorage` deduplicates a concurrent fetch; no write when the cache policy does not write -- `DefaultImageMemoryCache` and `DefaultImageProgressMemoryCache` over a recording fake fetch worker; the Mock caches always hit, so they are unusable here -- A
- S/Core/Services/Image Memory Cache/DefaultImageMemoryCache.swift:46,86,105,121 -- get, set, delete, `deleteAllSizes`, `deleteAll(type:)`, `copy` -- delete of one key keeps siblings; `deleteAllSizes` removes only matching parameter; `copy` carries the original and all sizes -- init, image from `init(size:color:)` -- A
- S/Core/Services/Image Disk Cache/DefaultImageDiskCache.swift:82,128,147,205,233,315,329,414 -- disk cache -- set then get round trip; delete one; `deleteAllSizes` by hash prefix; `deleteAll(type:)`; `copy` keeps the `_WxH` suffix; `evictIfNeeded` removes by age, then by least-recent use down to the size limit -- `init(rootURL:configuration:)` over a temp directory; set file modification dates to `Date(timeIntervalSince1970: 0)` or `Date.distantFuture` with a large `maxAge`, never `Date.now` -- A
- S/Core/Services/User Defaults Service/DefaultUserDefaultsService.swift:53,80,107,125 -- get, raw-representable, codable -- missing key throws `failedToGet`; wrong type throws `CastingError`; unknown raw value throws; codable encode and decode failures map to the service's errors; delete removes -- throwaway `UserDefaults(suiteName:)` removed after each test -- A
- S/Core/Utilities/Generic States and Models/ (24 files) -- state `init` truth tables and `setNextState()` -- Focused and Loading win over Pressed; Disabled wins over all; pressed variants map to their opposite or next state, Disabled stays; Off, On, Indeterminate cycles in order; model `value(for:)`, `init(_:)`, `map` -- one parameterized table over `allCases` per family. `setNextState` exists in CollapsedExpanded, DeselectedSelected, OffOn, OffOnIndeterminate and their Disabled, Pressed, PressedDisabled variants only. Test behavior, not the memberwise init -- A
- S/Core/Extensions/CoreGraphics/CGSize/CGSize+Quantized.swift:11,43 -- `quantized()` (internal, drives cache keys) -- step 8, 16, 32 buckets by size; aspect ratio preserved; width-over-height branch; zero and negative pass through -- table, `@testable` -- A
- S/Data/Repositories/Image Repository/ImageRepository.swift:112,176,326 -- `cacheCost`, `diskIdentifier`, `readsFromCache`, and `ImageDiskCacheResizedKey` quantizing -- identifier formats `data_<sha>`, `asset_<bundle>_<name>`, `local_`, `remote_`; `.image` gives nil; cost grows with size -- table -- A
- S/Core/Utilities/Atomics/AtomicNumber.swift:66, AtomicContainer.swift:31,36 -- `getAndModify`, `modifyAndGet`, `modify`, `setValue` -- return the old or new value as named; concurrent increments sum exactly -- init -- A

#### Priority B

- S/Core/Utilities/Data State/PaginatedDataState.swift:40,97 -- `isNextPageStatusVisible`, `reset` -- one table over page states -- B
- S/Core/Utilities/ModuleVersion.swift:47,114 -- `versionString(showsPatch:)`, `patchUnwrapped`, `id`, malformed strings (see Possible Bugs 5) -- table -- B
- S/Core/Utilities/DigitalTimeFormatter.swift:59,148 -- negative input returns nil (no existing assertion found), `Double` overload -- table -- B
- S/Core/Utilities/AbsoluteFractionMeasurement.swift:27,35 and PointPixelMeasurement.swift:21,36 -- zero dimension and zero scale guards, rounding rules -- table -- B
- S/Core/Extensions/Foundation/Array/Array+BinaryAppend.swift:18 -- only the middle position is tested; add front, back, empty, duplicates -- B
- S/Core/Extensions/Foundation/Array/Array+Prepending.swift:25,47 -- mutating `prepend` and `prepend(contentsOf:)` untested -- B
- S/Core/Utilities/Unknown Case/UnknownCaseRepresentable.swift:29,32 and Decoder+ContainsUnknownKeys.swift:28 -- `isUnknown`, `knownCases`; unknown keys listed, true when any present -- B
- VCoreShared String+HexColorRGBValues.swift:11 (path from `Sources/VCoreShared`, `package` API, `@testable import VCoreShared`) -- invalid characters, `#` prefix, length other than 6 (see Possible Bugs 6) -- table -- B
- S/Presentation/Navigation/Modal Presenter/Root/ModalPresenterRootWorkManager.swift:27,32 -- work queued while disabled flushes in order on `setIsEnabled(true)`; a reentrant drain is safe -- init, `@testable` -- B
- S/Presentation/Navigation/Modal Presenter/Context (Internal)/ModalPresenterInternalContextKey.swift:15 and ModalPresenterInternalContextRegistrar.swift:21 -- key "root" vs "root-<id>"; same context per key -- B
- S/Core/Utilities/Observation Containers/AsyncStreamingObservationContainer.swift:49,69 and PublishingObservationContainer.swift:51 -- stream broadcasts to each subscriber and finishes on deinit; publisher emits the new value -- held stream, bounded poll -- B
- S/Core/Utilities/Edge Insets/EdgeInsets+Helpers.swift:127, EdgeInsetsAxis.swift:35,56 -- `map`, axis conversions -- table -- B
- S/Core/Extensions/Foundation/Date/Date+Age.swift:15 -- existing test asserts `!= nil` on `Date()`; `[extract]` a clock parameter, then assert exact ages -- B
- S/Presentation/UIKit/Carousel UICollection View Flow Layout/CarouselUICollectionViewFlowLayoutItemSize.swift:33 (iOS only) -- `size(containerSize:)`; `indexOfCenterItem` at CarouselUICollectionViewFlowLayout.swift:166 is `[extract]` -- B
- S/Presentation/SwiftUI/AlignedGridLayout.swift:152 -- `calculateRects` is private inside a `Layout`; `[extract]` an internal function over `[CGSize]`, bound width, spacing, alignment; the Possible Bugs 1 behaviors live here -- B
- S/Core/Utilities/Layout Directions, Text Line Type, Text Line Limit Type, Dynamic Type Size Type -- custom `==` and `reversed` over many cases -- one table each, no per-case tests -- B
- Macro diagnostics, XCTest -- untested `RawStringError` messages: `accessLevelModifier`, `colorSpace`, `comment`, `conformances`, `opacity`, `rawType`, "Invalid coding key", "Invalid key", "Invalid property name", "Invalid value", "Failed to generate macro expansion". The `ColorMacro` colorSpace and opacity diagnostics are the clearest misses -- B

Coverage note: the 100+ extension suites (Array, Collection, Sequence, Set, StringProtocol, Range, Comparable, FloatingPoint, BinaryInteger, Calendar, Date components, CaseIterable, OptionSet, Optional, JSON coders, CG types, Color, NSColor and UIColor, AttributedString, URLResponse) were matched by name against Sources and spot-checked, not read line by line. A name match does not prove branch coverage.

## Skipped

Real branching, left out on purpose:

- S/Domain/Stores/ImageStore -- forwards plus `Image` conversion, `UIApplication` background task, notification subscription
- Image Memory, Disk, Progress, Fetch Worker Mocks; `DefaultImageRepositoryFetchWorker` -- Photos, URLSession, PHAsset wrappers
- `DefaultKeychainService` and its Configuration, `KeychainStorage`, `PublishedKeychainStorage`, `MockUserDefaultsService` -- Security framework wrapper, trivial query dictionaries, mocks
- `LocalizationManager` -- reads `Bundle.main`, `UserDefaults.standard`, `fatalError`; `[extract]` the locale resolution if wanted. `VCoreLocalizationManager` -- static strings
- `Locale+DisplayName`, `Bundle+Info`, `NWPathStatus+IsConnected`, `DefaultNetworkReachabilityService`, `ProcessInfo+IsPreview` and `IsTestsRun`, `WKInterfaceDevice+IsSimulator` -- framework wraps
- `KeyboardObserver` (`[extract]` the offset math), `SystemKeyboardInfo` (iOS userInfo parsing, defaults only), `DeviceOrientationObserver` -- UIKit notifications
- `BaseErrorProtocol` (equality by code only, a design point), `CastingError`, `BasicAnimation`, `SensoryFeedbackTrigger`, `SendableTask` -- thin
- `View+*` modifiers, `SurfaceStyle` and `GenericStateSurfaceStyle` storage mapping, HTTP header field structs (`@CodingKeysGeneration` constants), `URLRequest+AddHTTPHeaderFields` (could be B)
- Presentation views: `CenterAligned` and `RightAligned` flow layouts, `InfiniteScrolling*`, `CarouselUICollectionViewFlowLayout.targetContentOffset` (`[extract]`), Modal Presenter views, `PlainDisclosureGroup`, `TouchSensitiveContainer`, `ParameterizedProgressView`, alert and dialog parameter wrappers, `ResponderChainToolbar`
- `Deprecations.swift` -- forwards
- `Image+SystemImageWithWeight`, `Color+Dynamic`, `PlatformDynamic`, `PrimaryInverted`, `InitWithRGBA`, `CGImage+Decoded`, `NSImage` and `UIImage` extras that delegate to the framework
- `Binding.unwrappedBinding`, `NavigationPath.append(contentsOf:)`, `removeAll` -- one-liners
- Macro implementation beyond diagnostics -- already covered in XCTest

## Existing Tests

Counts are over `Tests/VCoreTests`. 119 files contain `@Test`.

- Test-prefixed functions in Swift Testing suites: 284 functions in 112 files. List: `grep -rlE "@Test" Tests | while read f; do grep -E "^\s*func test" "$f"; done`. Paths contain spaces, so loop with `find -print0` and `read -d ''`. Of those, 41 are exactly `func test()` (`grep -rE "^\s*func test\("`). Not violations, because XCTest needs the prefix: `PublisherAsignWeakTests` (leak check), the eight macro XCTest classes, and `UninitializableMacroTests.test()`.
- Bare `@Suite`: 111 files. Command: `grep -rlE "^@Suite$" Tests`. The one with traits, `MultipartFormDataBuilderTests` (`.enabled(if:)`, `.timeLimit`), is correct.
- Missing `// MARK: Tests`: 79 of 119 files (73 `MARK: Tests` lines exist, 79 files have no MARK). Command: `grep -rL "MARK: Tests"` over the `@Test` files.
- Redundant `@MainActor`: T/Tests/Core/Utilities/Data State/PaginatedDataStateLoaderTests.swift:12; its nested `PageFetcher` at the same file is `@MainActor` as well.
- Value-only suites that are a bare `struct` and need `nonisolated` (UIKit and AppKit ones are a judgment call, as main-thread UIKit may need the actor): NSLayoutConstraintStoringTests, NSLayoutConstraintWithPriorityTests, CGRectToNSLayoutConstraintsTests, UIImageCroppedTests, UIImageRotatedTests, UIViewControllerWithTabBarItemTests, UIViewControllerIsRootViewControllerTests, UIViewRoundCornersTests, UIViewApplyShadowTests, UINavigationBarHeightTests, UIStackViewConfigureTests. Bare `struct` that are probably correct (async or main-actor work): UnknownCaseTests, FetchDataStateTests, PaginatedDataStateTests, ManagedTaskTests, KeyedManagedTaskTests, DefaultImageRepositoryTests.
- `final class` suites that should be `struct`: T/Tests/Core/Extensions/UIKit/UIColor/UIColorInitWithHexTests.swift:15, T/Tests/Core/Global Functions/KeyPathEqualityAndComparisonTests.swift:13.
- Per-case `test(...)` helpers: AttributedStringInitWithAttributeContainersTests.swift:219 (`private func test(string:tagNames:result:)` with `testable` and `Wrapper`, called from 13 tests); CalendarNumberOfDaysInMonthTests.swift:30 (parameterized test named `test(year:numberOfDaysInMonths:)`, parameters lack `expected`, loops months inline, declares `numberOfDaysInMonth1/2`).
- `result` that is not a `Result`: CollectionFirstAndLastIndexAndElementTests.swift:21,35; CollectionFirstAndLastIndexAndElementOfTypeTests.swift:28,35,45,52; MultipartFormDataBuilderTests.swift:80 (`[String: Any]`); the AttributedString suite's `result:` label. PaginatedDataStateLoaderTests.swift:355 is a real `Result` and is fine.
- Expected value without `expected` prefix: universal. The word `expected` appears nowhere in Tests. Almost every test compares inline literals, so the fix is to bind `let expectedOutput` where a value is named at all.
- Sleep: T/Tests/Core/Extensions/Concurrency/Task Group/TaskGroupChildTaskValuesTests.swift:28,56 -- `Task.sleep(for: .milliseconds(100))` inside child tasks to simulate work. Not a wait for a call, but a real delay; remove.
- Unbounded wait: PublishedBufferedValues test (`PublisherBufferedValuesTests.swift`) -- `await iterator.next()` loops with no bound. MultipartFormDataBuilderTests -- real network request to an external host gated on reachability; on macOS the UIKit blocks drop out, `files` is `[:]`, and the test returns silently on `guard response.isSuccessHTTPStatusCode else { return }`, so it asserts nothing. It is also a single `test()`. Rewrite offline (see Gaps). DefaultImageRepositoryTests uses `withTimeout`, which is bounded and fine.
- `Date()` and weak assertions: DateAgeTests.swift:19-32 uses `Date()` and asserts `!= nil`. LocaleIsEquivalentTests reads `Locale.current` and gates its assertions behind `if let`, so it can pass by skipping. CollectionRandomElementsTests.swift:18-20 uses unpinned `Int.random` inside `10.times`.
- Several facts that should be a table: 22 files, 77 `do { }` blocks. Command: `grep -rc "^\s*do {" Tests`. Largest: OptionalComparisonTests (30 expects), BinaryIntegerClampedToRangeTests (24), StringProtocolNonEmptyTests (16), Comparable clamped (15), FloatingPoint clamped (12), Double rounded (12), DigitalTimeFormatterTests.testAllComponents (10 facts), ModuleVersionTests.testInitWithString (8), MultipartFormDataFileTests.testFilename (4 blocks), CGSizeScaledTests.
- ModuleVersionTests.testEquatable tests ordering, so the name is wrong; its loop `for j in 0..<versions.count - i - 1 { if i < j ...` compares only a subset.
- Thin or misleading: SessionManager tests are named `testValidID` and `testInvalidID` and leave `currentID` unread; ColorInitWithHexTests is one `test()` with no invalid-string case; FetchDataStateTests covers failure and reset only.
- Force-unwrap: none in Swift Testing code. The one `!` is `URL(string:)!` inside a macro expansion string literal.
- Suite testing a mock: none. Two suites in one file: none. Caseless-enum app fixture: none (`Gender` and `CardinalDirection` are private test types, fine).
- Wrapper tests that test Apple code (user said not to; candidates for deletion, the user's call): UIViewApplyShadowTests, UIViewRoundCornersTests, UIViewControllerWithTabBarItemTests, UINavigationBarHeightTests, UIStackViewConfigureTests, UIViewControllerIsRootViewControllerTests, the NSLayoutConstraint tests, UIRectCornerAdditionalOptionsTests, CACornerMaskAdditionalOptionsTests, ImageInitWithDataTests, UIFont and NSFont styling tests.
- XCTest files that stay XCTest: eight macro classes (CaseName 10 tests, CodingKeys 8, Memberwise 16, OptionSet 7, Uninitializable 1, Color hex string 3, hex UInt 4, URL 2) and `PublisherAssignWeakTests`. The skill wants a comment saying why; only the leak check and the Uninitializable file were checked for one.
- UnknownCaseTests.decodesUnknownCaseAsUnknown is `.enabled(if: isTestsRun)`; its own comment says `swift test` does not set the flag, so it is skipped under `swift test` and runs only under `xcodebuild`.

## Possible Bugs

By reading only. None was run.

1. S/Presentation/SwiftUI/AlignedGridLayout.swift `calculateRects` (line 152) -- the wrap check adds horizontal spacing for the first item of a row and again after the previous item, so items wrap one spacing early; an item wider than `boundWidth - spacing` is pushed to a second row, leaving an empty first row; `sizeThatFits` (line 110) reads `rects.last?.maxY` of the last item, so the height is under-reported when the last item is shorter than a sibling in its row.
2. S/Core/Extensions/CoreGraphics/CGSize/CGSize+Quantized.swift:43 -- input `CGSize(3, 2)` quantizes to `(0, 0)`, since `(3/8).rounded() * 8 == 0`. Extreme aspect ratios zero the shorter side. The result feeds cache keys.
3. S/Core/Utilities/Multipart Form Data Builder/MultipartFormDataBuilder+JSONBuilder.swift:43 -- `case let bool as Bool` is first, so an `NSNumber` 1 or 0 from `JSONSerialization` (input `{"count": 1}`) renders `true`. `appendArray` (line 85) recurses only for `[[String: Any]]`; a `[[Int]]` falls to `String(describing:)`. FileBuilder.swift:43 silently drops an `AnyMultipartFormDataFile` that is not a `MultipartFormDataFile`.
4. S/Core/Utilities/DigitalTimeFormatter.swift:148 and PointPixelMeasurement.swift:36 -- `Int(...)` of `.nan` or `.infinity` traps, with no `// Unsafe` comment.
5. S/Core/Utilities/ModuleVersion.swift:47 -- `compactMap { Int($0) }` drops empty components: `"1..2"` parses as 1.2, `".5"` as 5.0, `"1."` as 1.0.
6. VCoreShared String+HexColorRGBValues.swift:11 -- a failed `scanHexInt64` yields 0, so `"GGGGGG"` is black and `"12345G"` is 0x12345 instead of nil. Used by `Color(hex:)`, `UIColor(hex:)`, and the macros.
7. S/Core/Utilities/Data State/QueryDataStateLoader.swift:141 -- the async `fetch(isRefresh:)` sets `.idle` on cancellation even for a refresh, discarding the shown success. `fetchDataState` guards on `.loading` and the sync variant leaves the state, so the three paths disagree.
8. S/Presentation/UIKit/Carousel UICollection View Flow Layout/CarouselUICollectionViewFlowLayout.swift:128 -- `proposedContentOffset.x + proposedContentOffset.x * velocity.x + midSide` multiplies the offset by the velocity, which reads as an offset-for-velocity mix-up.
9. S/Core/Utilities/Layout Directions/LayoutDirectionVertical.swift:57 -- `toEdgeSet` returns `Edge`, not `Edge.Set` as its siblings do (API inconsistency).
10. S/Core/Services/Image Disk Cache/DefaultImageDiskCache.swift:329 -- `evict` logs `.error` for a directory that does not exist yet (noise).
11. `LocalizationManager` locale setter ignores the result of `validateLocaleIsAdded`, so an unknown locale is set anyway after a warning.

## Checks and Shared Files

- Test command: `swift test` from the repo root (macOS). It skips every `#if canImport(UIKit)` suite, the macOS-gated macro tests run, and `decodesUnknownCaseAsUnknown` is skipped. iOS suites run only under `xcodebuild test -scheme VCore -destination 'platform=iOS Simulator,name=<iPhone>'` with the plan. Build check from CLAUDE.md: `xcodebuild -scheme VCore -destination 'generic/platform=iOS Simulator' build -quiet`.
- Test plan: `VCore.xctestplan` lists only `VCoreTests`, parallelizable. New suites go into `VCoreTests`, so no plan edit is needed.
- `Package.swift`: no target to add. `VCoreTests` already depends on VCore, VCoreShared, VCoreMacrosImplementation, and SwiftSyntaxMacrosTestSupport. All targets use `defaultIsolation(MainActor)`, language mode 6, tools 6.4. `@testable import VCoreShared` works for its `package` API.
- Shared fixtures to add, each an `@Uninitializable struct`, never an enum: a recording or held fake for the image caches and the fetch worker; a temp-directory helper for the disk cache; a suite-scoped `UserDefaults` helper. Reuse `HeldOperation` and `Task.settle()` (T/Core/Utilities). Build images with the library's `init(size:color:)`.
- Governing skills for the touched files: swift-testing, swift-naming, swift-formatting, swift-spacing, swift-explicit-types, swift-code-organization, swift-concurrency, swift-comments, swift-safety, swift-idioms, swift-lint, swift-control-flow, swift-unknown-cases (UnknownCase tests), swift-data-state (data state suites), swift-service and swift-repository (image cache and repository suites, as the sources follow them).
