//
//  ProductEditView.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import SwiftUI

// 상품 추가/수정 폼 (sheet)
struct ProductEditView: View {
    @StateObject private var viewModel: ProductEditViewModel
    @Environment(\.dismiss) private var dismiss

    init(product: Product? = nil) {
        _viewModel = StateObject(wrappedValue: ProductEditViewModel(product: product))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("상품명") {
                    TextField("예: 새우깡", text: $viewModel.name)
                }
                Section("가격 (KRW)") {
                    HStack {
                        Image(systemName: "wonsign.circle.fill")
                            .foregroundStyle(.secondary)
                        TextField("예: 1500", text: $viewModel.priceText)
                            .keyboardType(.numberPad)
                    }
                }
                Section("카테고리") {
                    Picker("카테고리", selection: $viewModel.category) {
                        ForEach(ProductCategory.allCases) { category in
                            Label("\(category.displayName) (\(category.shelfLabel))",
                                  systemImage: category.symbol)
                                .tag(category)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
            }
            .navigationTitle(viewModel.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        viewModel.save()
                        dismiss()
                    }
                    .disabled(!viewModel.canSave)
                }
            }
        }
    }
}

#Preview {
    ProductEditView()
}
