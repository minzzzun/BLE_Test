//
//  NearbyViewModel.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import Foundation
import Combine

@MainActor
class NearbyViewModel: ObservableObject {

    @Published var nearbyTags: [NearbyTag] = []
    @Published var isScanning = false
    @Published var useHeaderNodeMode = false
    @Published var products: [Product] = []

    private let proximity = ProximityManager.shared
    private let store = ProductStore.shared
    private var cancellables = Set<AnyCancellable>()

    init() { setupBindings() }

    // 가장 가까운(=RSSI 최대) 태그/카테고리
    var nearestCategory: ProductCategory? { nearbyTags.first?.category }
    var nearestTagName: String? { nearbyTags.first?.name }
    var nearestRSSI: Int? { nearbyTags.first?.rssi }

    var nearbyProducts: [Product] {
        guard let category = nearestCategory else { return [] }
        return products.filter { $0.category == category }
    }

    // MARK: - 액션
    func toggleScan() {
        isScanning ? proximity.stopScan() : proximity.startScan()
    }

    func setHeaderNodeMode(_ on: Bool) {
        proximity.useHeaderNodeMode = on
    }

    func assign(_ category: ProductCategory, to tagName: String) {
        proximity.assign(category, toTagNamed: tagName)
    }

    private func setupBindings() {
        proximity.$nearbyTags
            .receive(on: DispatchQueue.main).assign(to: &$nearbyTags)
        proximity.$isScanning
            .receive(on: DispatchQueue.main).assign(to: &$isScanning)
        proximity.$useHeaderNodeMode
            .receive(on: DispatchQueue.main).assign(to: &$useHeaderNodeMode)
        store.$products
            .receive(on: DispatchQueue.main).assign(to: &$products)
    }
}
