//
//  NearbyTag.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import Foundation

// 근접 스캔으로 잡힌 주변 태그 (RSSI 클수록 가까움)
struct NearbyTag: Identifiable, Equatable {
    let id: UUID
    let name: String
    var rssi: Int
    var category: ProductCategory?
}
