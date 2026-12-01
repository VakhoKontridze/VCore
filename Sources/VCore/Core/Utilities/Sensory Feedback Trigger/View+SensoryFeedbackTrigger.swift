//
//  View+SensoryFeedbackTrigger.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 03.08.25.
//

public import SwiftUI

@available(visionOS 26.0, *)
extension View {
    /// Plays feedback when `SensoryFeedbackTrigger` is triggered.
    ///
    ///     @State private var sensoryFeedbackTrigger: SensoryFeedbackTrigger = .init()
    ///
    ///     var body: some View {
    ///         Button("Trigger") {
    ///             sensoryFeedbackTrigger.trigger()
    ///         }
    ///         .sensoryFeedback(.success, trigger: sensoryFeedbackTrigger)
    ///     }
    ///
    public func sensoryFeedback(
        _ feedback: SensoryFeedback,
        trigger: SensoryFeedbackTrigger
    ) -> some View {
        self
            .sensoryFeedback(feedback, trigger: trigger.value)
    }
}
