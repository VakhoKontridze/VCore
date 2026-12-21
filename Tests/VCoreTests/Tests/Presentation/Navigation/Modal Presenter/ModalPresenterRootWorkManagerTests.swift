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
        let subject: Subject = Self.makeManager()

        subject.manager.addWork(Self.work(linkID: "a"))
        subject.manager.addWork(Self.work(linkID: "b"))

        #expect(subject.recorder.events.isEmpty)
    }

    @Test
    func flushesHeldWorkInOrderWhenEnabled() {
        let subject: Subject = Self.makeManager()

        subject.manager.addWork(Self.work(linkID: "a"))
        subject.manager.addWork(Self.work(linkID: "b"))
        subject.manager.setIsEnabled(true)

        #expect(subject.recorder.events == ["begin a", "end a", "begin b", "end b"])
    }

    @Test
    func runsWorkAtOnceWhileEnabled() {
        let subject: Subject = Self.makeManager()

        subject.manager.setIsEnabled(true)
        subject.manager.addWork(Self.work(linkID: "a"))

        #expect(subject.recorder.events == ["begin a", "end a"])
    }

    @Test
    func holdsWorkAgainWhenDisabled() {
        let subject: Subject = Self.makeManager()

        subject.manager.setIsEnabled(true)
        subject.manager.setIsEnabled(false)
        subject.manager.addWork(Self.work(linkID: "a"))

        #expect(subject.recorder.events.isEmpty)

        subject.manager.setIsEnabled(true)

        #expect(subject.recorder.events == ["begin a", "end a"])
    }

    @Test
    func finishesRunningWorkBeforeStartingWorkAddedByIt() {
        let subject: Subject = Self.makeManager(
            onWork: { (linkID, manager) in
                if linkID == "a" {
                    manager.addWork(Self.work(linkID: "c"))
                }
            }
        )

        subject.manager.addWork(Self.work(linkID: "a"))
        subject.manager.addWork(Self.work(linkID: "b"))
        subject.manager.setIsEnabled(true)

        #expect(
            subject.recorder.events == [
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
    ) -> Subject {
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

        return Subject(
            manager: manager,
            recorder: recorder
        )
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
    private struct Subject {
        let manager: ModalPresenterRootWorkManager
        let recorder: Recorder
    }

    private final class Recorder {
        // MARK: Properties
        var events: [String] = []
        var cancellable: AnyCancellable?
    }
}
