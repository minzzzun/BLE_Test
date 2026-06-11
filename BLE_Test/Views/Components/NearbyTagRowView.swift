//
//  NearbyTagRowView.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import SwiftUI

// 주변 태그 한 줄 + 카테고리 매핑(mode1)
struct NearbyTagRowView: View {
    let tag: NearbyTag
    let allowAssign: Bool
    var onAssign: (ProductCategory) -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "dot.radiowaves.left.and.right")
                .foregroundStyle(.blue)

            VStack(alignment: .leading, spacing: 2) {
                Text(tag.name).font(.subheadline)
                Text("\(tag.rssi) dBm").font(.caption2).foregroundStyle(.secondary)
            }

            Spacer()

            if allowAssign {
                Menu {
                    ForEach(ProductCategory.allCases) { category in
                        Button {
                            onAssign(category)
                        } label: {
                            Label(category.displayName, systemImage: category.symbol)
                        }
                    }
                } label: {
                    categoryLabel
                }
            } else {
                categoryLabel
            }
        }
        .padding(.vertical, 2)
    }

    private var categoryLabel: some View {
        Text(tag.category?.displayName ?? "미지정")
            .font(.caption)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(tag.category == nil ? Color.gray.opacity(0.2) : Color.blue.opacity(0.15),
                        in: Capsule())
    }
}
