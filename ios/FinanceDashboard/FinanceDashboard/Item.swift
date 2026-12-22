//
//  Item.swift
//  FinanceDashboard
//
//  Created by Buster Henderson on 12/22/26.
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
