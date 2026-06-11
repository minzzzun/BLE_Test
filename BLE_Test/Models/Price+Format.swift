//
//  Price+Format.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import Foundation

extension UInt32 {
    // 1000 → "1,000" (천 단위 콤마)
    var formattedKRW: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: self)) ?? String(self)
    }
}
