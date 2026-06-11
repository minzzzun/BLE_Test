//
//  ScanStatusView.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import SwiftUI

// 화면 상단 연결/블루투스 상태 표시줄
struct ScanStatusView: View {
    let statusText: String
    let isBluetoothOn: Bool
    let isScanning: Bool
    let isConnected: Bool
    var onDisconnect: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: isBluetoothOn
                  ? "wave.3.right.circle.fill" : "wave.3.right.circle")
                .font(.title2)
                .foregroundStyle(isBluetoothOn ? .blue : .gray)

            Text(statusText)
                .font(.subheadline)
                .lineLimit(1)

            Spacer()

            if isScanning {
                ProgressView()
            }
            if isConnected {
                Button(action: onDisconnect) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.red)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
    }
}
