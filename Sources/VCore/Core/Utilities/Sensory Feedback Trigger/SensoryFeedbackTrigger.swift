//
//  SensoryFeedbackTrigger.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 03.08.25.
//

public import SwiftUI

/// Allows for the trigger of sensory feedback without specifying underlying triggering types.
@Observable // Needed for trigger to work
@available(visionOS 26.0, *)
public final class SensoryFeedbackTrigger {
    // MARK: Properties
    var value: Int = 0

    // MARK: Initializers
    /// Initializes `SensoryFeedbackTrigger`.
    public init() {}

    // MARK: Trigger
    /// Triggers a feedback.
    public func trigger() {
        value &+= 1
    }

    // MARK: Callable Object
    /// Triggers a feedback.
    public func callAsFunction() {
        trigger()
    }
}
