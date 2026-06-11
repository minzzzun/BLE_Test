//
//  NearbyView.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import SwiftUI

// 근접 매대 감지 (Phase 3 Step A)
struct NearbyView: View {
    @StateObject private var viewModel = NearbyViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                modePicker
                NearbyBannerView(
                    category: viewModel.nearestCategory,
                    tagName: viewModel.nearestTagName,
                    rssi: viewModel.nearestRSSI
                )
                tagAndProductList
            }
            .padding(.top, 8)
            .navigationTitle("근처 매대")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: viewModel.toggleScan) {
                        Image(systemName: viewModel.isScanning
                              ? "stop.circle.fill" : "dot.radiowaves.left.and.right")
                    }
                }
            }
        }
    }

    private var modePicker: some View {
        Picker("근접 판단", selection: Binding(
            get: { viewModel.useHeaderNodeMode },
            set: { viewModel.setHeaderNodeMode($0) }
        )) {
            Text("앱 매핑").tag(false)
            Text("헤더노드").tag(true)
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
    }

    private var tagAndProductList: some View {
        List {
            if !viewModel.nearbyProducts.isEmpty {
                Section("이 매대 상품") {
                    ForEach(viewModel.nearbyProducts) { product in
                        ProductRowView(product: product)
                    }
                }
            }
            Section("주변 태그 (RSSI 순)") {
                if viewModel.nearbyTags.isEmpty {
                    Text(viewModel.isScanning ? "스캔 중..." : "우측 상단에서 스캔하세요.")
                        .foregroundStyle(.secondary)
                }
                ForEach(viewModel.nearbyTags) { tag in
                    NearbyTagRowView(tag: tag, allowAssign: !viewModel.useHeaderNodeMode) {
                        viewModel.assign($0, to: tag.name)
                    }
                }
            }
        }
    }
}

#Preview {
    NearbyView()
}
