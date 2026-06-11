//
//  NearbyBannerView.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import SwiftUI

// "가장 가까운 매대" 안내 배너
struct NearbyBannerView: View {
    let category: ProductCategory?
    let tagName: String?
    let rssi: Int?

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: category?.symbol ?? "questionmark.circle")
                .font(.largeTitle)
                .foregroundStyle(category == nil ? .gray : .blue)

            VStack(alignment: .leading, spacing: 4) {
                Text("가까운 매대")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let category {
                    Text("\(category.displayName) (\(category.shelfLabel))")
                        .font(.title2.bold())
                } else {
                    Text("판단 불가")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                if let tagName, let rssi {
                    Text("\(tagName) · \(rssi) dBm")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal)
    }
}
