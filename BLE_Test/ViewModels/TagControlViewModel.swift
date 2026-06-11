//
//  TagControlViewModel.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//

import Foundation
import Combine

@MainActor
class TagControlViewModel: ObservableObject {

    @Published var priceText: String = ""
    @Published var connectedTagName: String?
    @Published var writeResult: BLEWriteResult?

    let presets: [UInt32] = [1000, 2000, 5000, 10000]

    private let manager = BLEManager.shared
    private var cancellables = Set<AnyCancellable>()

    init() { setupBindings() }

    // 입력값이 유효한 양의 정수인지
    var canSend: Bool { parsedPrice != nil }

    var parsedPrice: UInt32? {
        let trimmed = priceText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, let value = UInt32(trimmed) else { return nil }
        return value
    }

    // 전송 결과 안내 문구
    var resultText: String? {
        switch writeResult {
        case .success(let p): return "\(p.formattedKRW)원 전송 완료"
        case .failure(let m): return "전송 실패: \(m)"
        case .none:           return nil
        }
    }

    var isSuccess: Bool {
        if case .success = writeResult { return true }
        return false
    }

    // MARK: - 액션
    func sendPrice() {
        guard let price = parsedPrice else { return }
        manager.writePrice(price)
    }

    func applyPreset(_ value: UInt32) {
        priceText = String(value)
    }

    func disconnect() { manager.disconnect() }

    private func setupBindings() {
        manager.$connectedTagName
            .receive(on: DispatchQueue.main).assign(to: &$connectedTagName)
        manager.$writeResult
            .receive(on: DispatchQueue.main).assign(to: &$writeResult)
    }
}
