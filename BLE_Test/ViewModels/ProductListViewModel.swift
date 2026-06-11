//
//  ProductListViewModel.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import Foundation
import Combine

@MainActor
class ProductListViewModel: ObservableObject {

    @Published var products: [Product] = []

    private let store = ProductStore.shared
    private var cancellables = Set<AnyCancellable>()

    init() { setupBindings() }

    var isEmpty: Bool { products.isEmpty }

    // 해당 카테고리의 상품 목록
    func products(in category: ProductCategory) -> [Product] {
        products.filter { $0.category == category }
    }

    // 상품이 하나라도 있는 카테고리만 (섹션 표시용)
    var nonEmptyCategories: [ProductCategory] {
        ProductCategory.allCases.filter { !products(in: $0).isEmpty }
    }

    func delete(_ product: Product) {
        store.delete(product)
    }

    private func setupBindings() {
        store.$products
            .receive(on: DispatchQueue.main)
            .assign(to: &$products)
    }
}
