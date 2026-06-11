//
//  PricePresetView.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import SwiftUI

// 자주 쓰는 가격 프리셋 버튼들
struct PricePresetView: View {
    let presets: [UInt32]
    var onSelect: (UInt32) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(presets, id: \.self) { value in
                    Button {
                        onSelect(value)
                    } label: {
                        Text("\(value.formattedKRW)원")
                            .font(.subheadline)
                    }
                    .buttonStyle(.bordered)
                    .tint(.blue)
                }
            }
            .padding(.vertical, 4)
        }
    }
}
