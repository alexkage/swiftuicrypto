//
//  HapticManager.swift
//  SwiftUICrypto
//
//  Created by Alexander Rojas on 4/12/25.
//

import Foundation
import SwiftUI

class HapticManager {
    
    static private let generator = UINotificationFeedbackGenerator()
    
    static func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        generator.notificationOccurred(type)
    }
}
