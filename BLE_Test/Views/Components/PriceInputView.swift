//
//  PriceInputView.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import SwiftUI

// 숫자 키패드 가격 입력 필드
struct PriceInputView: View {
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding

    var body: some View {
        HStack {
            Image(systemName: "wonsign.circle.fill")
                .foregroundStyle(.secondary)
            TextField("예: 1000", text: $text)
                .keyboardType(.numberPad)
                .focused(isFocused)
                .font(.title3)
        }
    }
}
