//
//  Product.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import Foundation

// 상품 한 개를 나타내는 데이터 상자
struct Product: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var price: UInt32
    var category: ProductCategory
}
