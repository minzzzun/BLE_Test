//
//  ProductListView.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import SwiftUI

// 카테고리별 상품 리스트 (CRUD)
struct ProductListView: View {
    @StateObject private var viewModel = ProductListViewModel()
    @State private var showingAdd = false
    @State private var editingProduct: Product?

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isEmpty {
                    ContentUnavailableView(
                        "등록된 상품 없음",
                        systemImage: "cart.badge.plus",
                        description: Text("우측 상단 + 버튼으로 상품을 추가하세요.")
                    )
                } else {
                    productList
                }
            }
            .navigationTitle("상품")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingAdd = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                ProductEditView()
            }
            .sheet(item: $editingProduct) { product in
                ProductEditView(product: product)
            }
        }
    }

    private var productList: some View {
        List {
            ForEach(viewModel.nonEmptyCategories) { category in
                Section("\(category.displayName) (\(category.shelfLabel))") {
                    ForEach(viewModel.products(in: category)) { product in
                        ProductRowView(product: product)
                            .contentShape(Rectangle())
                            .onTapGesture { editingProduct = product }
                            .swipeActions {
                                Button(role: .destructive) {
                                    viewModel.delete(product)
                                } label: {
                                    Label("삭제", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
    }
}

#Preview {
    ProductListView()
}
