//
//  Item.swift
//  greekBuild
//
//  Created by Dief Myoma on 9/4/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
