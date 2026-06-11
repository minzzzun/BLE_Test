//
//  ScanView.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import SwiftUI

struct ScanView: View {
    @StateObject private var viewModel = ScanViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScanStatusView(
                    statusText: viewModel.statusText,
                    isBluetoothOn: viewModel.isBluetoothOn,
                    isScanning: viewModel.isScanning,
                    isConnected: viewModel.isConnected,
                    onDisconnect: viewModel.disconnect
                )
                Divider()
                tagList
            }
            .navigationTitle("SmartTag")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: viewModel.toggleScan) {
                        Image(systemName: viewModel.isScanning
                              ? "stop.circle.fill" : "arrow.clockwise.circle.fill")
                    }
                    .disabled(!viewModel.isBluetoothOn)
                }
            }
            // 연결되면 가격 수정 화면으로, 연결 끊기면 자동 복귀
            .navigationDestination(isPresented: Binding(
                get: { viewModel.isConnected },
                set: { if !$0 { viewModel.disconnect() } }
            )) {
                TagControlView()
            }
        }
    }

    private var tagList: some View {
        Group {
            if viewModel.tags.isEmpty {
                ContentUnavailableView(
                    "SmartTag 없음",
                    systemImage: "antenna.radiowaves.left.and.right.slash",
                    description: Text("우측 상단 버튼으로 주변 SmartTag를 스캔하세요.")
                )
            } else {
                List(viewModel.tags) { tag in
                    TagRowView(tag: tag) { viewModel.connect(to: tag) }
                }
                .listStyle(.plain)
            }
        }
    }
}

#Preview {
    ScanView()
}
