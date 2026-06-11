//
//  ScanViewModel.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import Foundation
import Combine

@MainActor
class ScanViewModel: ObservableObject {

    @Published var isBluetoothOn = false
    @Published var isScanning = false
    @Published var tags: [DiscoveredTag] = []
    @Published var connectionState: BLEConnectionState = .disconnected
    @Published var connectedTagName: String?
    @Published var isConnected = false

    private let manager = BLEManager.shared
    private var cancellables = Set<AnyCancellable>()

    init() { setupBindings() }

    // 화면 상단에 보여줄 상태 문구
    var statusText: String {
        switch connectionState {
        case .disconnected: return isScanning ? "주변 SmartTag 스캔 중..." : "대기 중"
        case .connecting:   return "연결 중..."
        case .connected:    return "\(connectedTagName ?? "SmartTag") 연결됨"
        case .failed(let m): return "연결 실패: \(m)"
        }
    }

    // MARK: - 액션
    func toggleScan() {
        isScanning ? manager.stopScan() : manager.startScan()
    }

    func connect(to tag: DiscoveredTag) { manager.connect(to: tag) }

    func disconnect() { manager.disconnect() }

    // MARK: - 바인딩 (Manager의 상태를 구독해 미러링)
    private func setupBindings() {
        manager.$isBluetoothOn
            .receive(on: DispatchQueue.main).assign(to: &$isBluetoothOn)
        manager.$isScanning
            .receive(on: DispatchQueue.main).assign(to: &$isScanning)
        manager.$discoveredTags
            .receive(on: DispatchQueue.main).assign(to: &$tags)
        manager.$connectionState
            .receive(on: DispatchQueue.main).assign(to: &$connectionState)
        manager.$connectedTagName
            .receive(on: DispatchQueue.main).assign(to: &$connectedTagName)
        manager.$connectionState
            .map { if case .connected = $0 { true } else { false } }
            .receive(on: DispatchQueue.main).assign(to: &$isConnected)
    }
}
