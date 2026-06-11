//
//  ProductRowView.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import SwiftUI

// 상품 리스트 한 줄
struct ProductRowView: View {
    let product: Product

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: product.category.symbol)
                .font(.title3)
                .foregroundStyle(.blue)
                .frame(width: 28)

            Text(product.name)
                .font(.body)

            Spacer()

            Text("\(product.price.formattedKRW)원")
                .font(.headline)
                .foregroundStyle(.primary)
        }
        .padding(.vertical, 2)
    }
}
