//
//  Task+Settle.swift
//  VCore
//
//  Created by Vakhtang Kontridze on 12/12/26.
//

import Foundation

nonisolated extension Task where Success == Never, Failure == Never {
    // Gives started tasks a bounded number of turns to suspend, when nothing they do can be observed
    static func settle() async {
        for _ in 0..<1_000 {
            await Task.yield()
        }
    }
}
