//
//  TagRowView.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import SwiftUI

// 스캔 리스트의 SmartTag 한 줄
struct TagRowView: View {
    let tag: DiscoveredTag
    var onConnect: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "tag.fill")
                .font(.title3)
                .foregroundStyle(.blue)

            VStack(alignment: .leading, spacing: 2) {
                Text(tag.name)
                    .font(.headline)
                HStack(spacing: 4) {
                    Image(systemName: rssiSymbol)
                        .font(.caption2)
                    Text("\(tag.rssi) dBm")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
            }

            Spacer()

            Button("연결", action: onConnect)
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
        }
        .padding(.vertical, 4)
    }

    // 신호 세기에 따라 안테나 심볼 변경
    private var rssiSymbol: String {
        switch tag.rssi {
        case ..<(-80): return "wifi.exclamationmark"
        default:       return "wifi"
        }
    }
}
