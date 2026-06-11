//
//  TagControlView.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import SwiftUI

// 연결된 SmartTag의 가격을 입력해 Write 하는 화면
struct TagControlView: View {
    @StateObject private var viewModel = TagControlViewModel()
    @FocusState private var priceFocused: Bool

    var body: some View {
        Form {
            Section("연결된 태그") {
                Label(viewModel.connectedTagName ?? "SmartTag", systemImage: "tag.fill")
                    .foregroundStyle(.blue)
            }

            Section("가격 입력 (KRW)") {
                PriceInputView(text: $viewModel.priceText, isFocused: $priceFocused)
                PricePresetView(presets: viewModel.presets) { viewModel.applyPreset($0) }
            }

            Section {
                Button {
                    priceFocused = false
                    viewModel.sendPrice()
                } label: {
                    Label("가격 전송", systemImage: "paperplane.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.canSend)
            }

            if let result = viewModel.resultText {
                Section {
                    Label(result, systemImage: viewModel.isSuccess
                          ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(viewModel.isSuccess ? .green : .red)
                }
            }
        }
        .navigationTitle("가격 수정")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack { TagControlView() }
}
