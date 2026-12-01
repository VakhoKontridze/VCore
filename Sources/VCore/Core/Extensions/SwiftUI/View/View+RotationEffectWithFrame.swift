//
//  View+RotationEffectWithFrame.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 28.11.23.
//

public import SwiftUI

extension View {
    /// Rotates `View`'s rendered output around the specified point, while adjusting the frame.
    ///
    ///     HStack(spacing: 0) {
    ///         Text("Lorem")
    ///             .border(.red)
    ///
    ///         Text("Lorem ipsum dolor")
    ///             .fixedSize()
    ///             .border(.blue)
    ///             .rotationEffectWithFrame(.degrees(-45))
    ///             .border(.green)
    ///     }
    ///     .border(.green)
    ///
    public func rotationEffectWithFrame(
        _ angle: Angle
    ) -> some View {
        modifier(RotationEffectWithFrameViewModifier(angle: angle))
    }
}

private struct RotationEffectWithFrameViewModifier: ViewModifier {
    // MARK: Properties
    private let angle: Angle

    @State private var size: CGSize = .zero
    private var bounds: CGRect {
        CGRect(origin: CGPoint.zero, size: size)
            .offsetBy(
                dx: -size.width / 2,
                dy: -size.height / 2
            )
            .applying(CGAffineTransform(rotationAngle: CGFloat(angle.radians)))
    }

    // MARK: Initializers
    init(
        angle: Angle
    ) {
        self.angle = angle
    }

    // MARK: Body
    func body(content: Content) -> some View {
        content
            .rotationEffect(angle)
            .background {
                GeometryReader { geometryProxy in
                    Color.clear
                        .task(id: geometryProxy.frame(in: .local)) {
                            size = geometryProxy.size
                        }
                }
                .allowsHitTesting(false) // Avoids blocking gestures
            }
            .frame(size: bounds.size)
    }
}

#if DEBUG

#Preview {
    HStack(spacing: 0) {
        Text("Lorem")
            .border(.red)

        Text("Lorem ipsum dolor")
            .fixedSize()
            .border(.blue)
            .rotationEffectWithFrame(.degrees(-45))
            .border(.green)
    }
    .border(.green)
}

#endif
