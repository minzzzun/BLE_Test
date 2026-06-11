//
//  ProductCategory.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import Foundation

// 매대 카테고리. groupID는 Phase 3 그룹 broadcast(01_esp32-ble-spec.md §2)와 연결.
enum ProductCategory: String, Codable, CaseIterable, Identifiable {
    case snack   // 과자 (A)
    case ramen   // 라면 (B)
    case daily   // 생필품 (C)

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .snack: "과자"
        case .ramen: "라면"
        case .daily: "생필품"
        }
    }

    var shelfLabel: String {
        switch self {
        case .snack: "A"
        case .ramen: "B"
        case .daily: "C"
        }
    }

    // 그룹 broadcast용 GroupID (LE 2바이트)
    var groupID: UInt16 {
        switch self {
        case .snack: 0x0001
        case .ramen: 0x0002
        case .daily: 0x0003
        }
    }

    var symbol: String {
        switch self {
        case .snack: "popcorn.fill"
        case .ramen: "fork.knife"
        case .daily: "basket.fill"
        }
    }
}
