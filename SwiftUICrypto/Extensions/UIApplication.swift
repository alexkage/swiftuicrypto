//
//  UIApplication.swift
//  SwiftUICrypto
//
//  Created by Alexander Rojas on 12/09/23.
//

import Foundation
import SwiftUI

extension UIApplication {
    
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
