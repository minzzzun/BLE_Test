//
//  DiscoveredTag.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import Foundation

// 스캔으로 발견한 SmartTag 한 개를 나타내는 데이터 상자
struct DiscoveredTag: Identifiable, Equatable {
    let id: UUID        // peripheral.identifier (iOS가 부여하는 식별자)
    let name: String    // 광고 Local Name (예: "SmartTag-001")
    var rssi: Int       // 신호 세기 (dBm) - 근접도 판단용
}
