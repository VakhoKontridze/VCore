//
//  AttributedString+InitWithAttributeContainer.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 06.02.24.
//

import OSLog
public import SwiftUI

nonisolated extension AttributedString {
    /// Initializes `AttributedString` with child `AttributedString` components created from mapping tag names to `AttributeContainer`s.
    ///
    ///     var body: some View {
    ///         Text(
    ///             AttributedString(
    ///                 string: "Lorem <a>ipsum dolor</a> sit amet, <b>consectetur adipiscing</b> elit",
    ///                 attributeContainers: [
    ///                     "a": {
    ///                         var container: AttributeContainer = .init()
    ///                         container.foregroundColor = Color.red
    ///                         container.font = Font.title.weight(.ultraLight)
    ///                         return container
    ///                     }(),
    ///                     "b": {
    ///                         var container: AttributeContainer = .init()
    ///                         container.foregroundColor = Color.blue
    ///                         container.font = Font.callout.weight(.bold)
    ///                         return container
    ///                     }()
    ///                 ]
    ///             )
    ///         )
    ///         .multilineTextAlignment(.center)
    ///         .foregroundStyle(.primary)
    ///         .font(.body)
    ///         .padding(.horizontal)
    ///     }
    ///
    public init(
        string: String,
        attributeContainers: [Character: AttributeContainer]
    ) {
        let tagNames: [Character] = .init(attributeContainers.keys)
        let components: [(tagName: Character?, substring: String)] = string.components(separatedByTagNames: tagNames)

        var result: AttributedString = .init()

        for component in components {
            var attributedString: AttributedString = .init(component.substring)

            if
                let tagName: Character = component.tagName,
                let attributeContainer: AttributeContainer = attributeContainers[tagName]
            {
                attributedString.setAttributes(attributeContainer)
            }

            result.append(attributedString)
        }

        self = result
    }
}

nonisolated extension String {
    // Examples:
    // `("Lorem <a>ipsum</a> dolor", ["a"])` -> `[(nil, "Lorem "), ("a", "ipsum"), (nil, " dolor")]`
    // `("Lorem <b>ipsum</b>", ["a"])` -> `[(nil, "Lorem <b>ipsum</b>")]`
    /*fileprivate*/ func components(
        separatedByTagNames tagNames: [Character]
    ) -> [(tagName: Character?, substring: String)] {
        var result: [(tagName: Character?, substring: String)] = []

        var index: Int = 0
        var isInsideTag: Bool = false
        var currentTagName: Character?
        var currentSubstring: String = ""

        while index < count {
            if
                !isInsideTag,
                index + 2 < count,
                self[index] == "<", // Unsafe (checked above)
                tagNames.contains(self[index+1]), // Unsafe (checked above)
                self[index+2] == ">" // Unsafe (checked above)
            {
                if !currentSubstring.isEmpty {
                    result.append((tagName: nil, substring: currentSubstring))
                }

                isInsideTag = true
                currentTagName = self[index+1] // Unsafe (checked above)
                currentSubstring = ""
                index += 3

            } else if
                isInsideTag,
                index + 4 <= count,
                self[index] == "<", // Unsafe (checked above)
                self[index+1] == "/", // Unsafe (checked above)
                self[index+2] == currentTagName, // Unsafe (checked above)
                self[index+3] == ">" // Unsafe (checked above)
            {
                result.append((self[index+2], currentSubstring)) // Unsafe (checked above)

                isInsideTag = false
                currentTagName = nil
                currentSubstring = ""
                index += 4

            } else {
                currentSubstring.append(self[index]) // Unsafe (checked above)

                index += 1
            }
        }

        // Terminates existing un-attributed component
        if !currentSubstring.isEmpty {
            result.append((tagName: nil, substring: currentSubstring))
        }

        return result
    }
}

#if DEBUG

#Preview {
    Text(
        AttributedString(
            string: "Lorem <a>ipsum dolor</a> sit amet, <b>consectetur adipiscing</b> elit",
            attributeContainers: [
                "a": {
                    var container: AttributeContainer = .init()
                    container.foregroundColor = Color.red
                    container.font = Font.title.weight(.ultraLight)
                    return container
                }(),
                "b": {
                    var container: AttributeContainer = .init()
                    container.foregroundColor = Color.blue
                    container.font = Font.callout.weight(.bold)
                    return container
                }()
            ]
        )
    )
    .multilineTextAlignment(.center)
    .foregroundStyle(.primary)
    .font(.body)
    .padding(.horizontal)
}

#endif
