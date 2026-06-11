//
//  ProductStore.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//
//  상품 리스트를 UserDefaults(JSON)로 로컬 저장/로드하는 Manager.
//

import Foundation
import Combine

class ProductStore: ObservableObject {

    static let shared = ProductStore()

    @Published private(set) var products: [Product] = []

    private let key = "products_v1"
    private let defaults = UserDefaults.standard

    private init() { load() }

    // MARK: - CRUD
    func add(_ product: Product) {
        products.append(product)
        save()
    }

    func update(_ product: Product) {
        guard let idx = products.firstIndex(where: { $0.id == product.id }) else { return }
        products[idx] = product
        save()
    }

    func delete(_ product: Product) {
        products.removeAll { $0.id == product.id }
        save()
    }

    func products(in category: ProductCategory) -> [Product] {
        products.filter { $0.category == category }
    }

    // MARK: - 영속화
    private func save() {
        guard let data = try? JSONEncoder().encode(products) else {
            print("❌ 상품 저장 인코딩 실패")
            return
        }
        defaults.set(data, forKey: key)
        print("💾 상품 \(products.count)개 저장")
    }

    private func load() {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([Product].self, from: data) else {
            products = []
            return
        }
        products = decoded
        print("📂 상품 \(products.count)개 로드")
    }
}
