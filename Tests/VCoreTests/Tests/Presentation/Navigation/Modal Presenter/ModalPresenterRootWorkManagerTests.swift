//
//  ModalPresenterRootWorkManagerTests.swift
//  VCoreTests
//
//  Created by Vakhtang Kontridze on 12.12.26.
//

import Combine
import Foundation
import Testing
@testable import VCore

struct ModalPresenterRootWorkManagerTests {
    // MARK: Tests
    @Test
    func holdsWorkWhileDisabled() {
        let (manager, recorder): (ModalPresenterRootWorkManager, Recorder) = Self.makeManager()

        manager.addWork(Self.work(linkID: "a"))
        manager.addWork(Self.work(linkID: "b"))

        #expect(recorder.events.isEmpty)
    }

    @Test
    func flushesHeldWorkInOrderWhenEnabled() {
        let (manager, recorder): (ModalPresenterRootWorkManager, Recorder) = Self.makeManager()

        manager.addWork(Self.work(linkID: "a"))
        manager.addWork(Self.work(linkID: "b"))
        manager.setIsEnabled(true)

        #expect(recorder.events == ["begin a", "end a", "begin b", "end b"])
    }

    @Test
    func runsWorkAtOnceWhileEnabled() {
        let (manager, recorder): (ModalPresenterRootWorkManager, Recorder) = Self.makeManager()

        manager.setIsEnabled(true)
        manager.addWork(Self.work(linkID: "a"))

        #expect(recorder.events == ["begin a", "end a"])
    }

    @Test
    func holdsWorkAgainWhenDisabled() {
        let (manager, recorder): (ModalPresenterRootWorkManager, Recorder) = Self.makeManager()

        manager.setIsEnabled(true)
        manager.setIsEnabled(false)
        manager.addWork(Self.work(linkID: "a"))

        #expect(recorder.events.isEmpty)

        manager.setIsEnabled(true)

        #expect(recorder.events == ["begin a", "end a"])
    }

    @Test
    func finishesRunningWorkBeforeStartingWorkAddedByIt() {
        let (manager, recorder): (ModalPresenterRootWorkManager, Recorder) = Self.makeManager(
            onWork: { (linkID, manager) in
                if linkID == "a" {
                    manager.addWork(Self.work(linkID: "c"))
                }
            }
        )

        manager.addWork(Self.work(linkID: "a"))
        manager.addWork(Self.work(linkID: "b"))
        manager.setIsEnabled(true)

        #expect(
            recorder.events == [
                "begin a",
                "end a",
                "begin b",
                "end b",
                "begin c",
                "end c"
            ]
        )
    }

    // MARK: Helpers
    private static func makeManager(
        onWork: @escaping (String, ModalPresenterRootWorkManager) -> Void = { (_, _) in }
    ) -> (manager: ModalPresenterRootWorkManager, recorder: Recorder) {
        let manager: ModalPresenterRootWorkManager = .init()
        let recorder: Recorder = .init()

        recorder.cancellable = manager
            .workSubject
            .sink { [weak manager] work in
                guard
                    let manager,
                    case .dismiss(let data) = work
                else {
                    return
                }

                recorder.events.append("begin \(data.link.linkID)")
                onWork(data.link.linkID, manager)
                recorder.events.append("end \(data.link.linkID)")
            }

        return (manager, recorder)
    }

    // MARK: Fixtures
    private static func work(linkID: String) -> ModalPresenterRootWorkManager.Work {
        .dismiss(
            ModalPresenterInternalContext.DismissData(
                link: ModalPresenterLink(linkID: linkID),
                completion: {}
            )
        )
    }

    // MARK: Types
    private final class Recorder {
        // MARK: Properties
        var events: [String] = []
        var cancellable: AnyCancellable?
    }
}
