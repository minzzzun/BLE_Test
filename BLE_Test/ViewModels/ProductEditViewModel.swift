//
//  ProductEditViewModel.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import Foundation
import Combine

@MainActor
class ProductEditViewModel: ObservableObject {

    @Published var name: String = ""
    @Published var priceText: String = ""
    @Published var category: ProductCategory = .snack

    let isEditing: Bool
    private let editingID: UUID?
    private let store = ProductStore.shared

    // product == nil → 신규 추가 / product != nil → 수정
    init(product: Product? = nil) {
        if let product {
            name = product.name
            priceText = String(product.price)
            category = product.category
            editingID = product.id
            isEditing = true
        } else {
            editingID = nil
            isEditing = false
        }
    }

    var title: String { isEditing ? "상품 수정" : "상품 추가" }

    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && UInt32(priceText) != nil
    }

    func save() {
        guard let price = UInt32(priceText) else { return }
        let product = Product(
            id: editingID ?? UUID(),
            name: name.trimmingCharacters(in: .whitespaces),
            price: price,
            category: category
        )
        if isEditing {
            store.update(product)
        } else {
            store.add(product)
        }
    }
}
