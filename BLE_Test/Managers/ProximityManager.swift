//
//  ProximityManager.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//
//  주변 태그를 연속 스캔해 RSSI 순으로 "가장 가까운 매대(카테고리)"를 판단.
//  모드: useHeaderNodeMode false=앱 매핑(테스트) / true=헤더노드 광고(펌웨어 필요, [09]).
//

import Foundation
import CoreBluetooth
import Combine

class ProximityManager: NSObject, ObservableObject {

    static let shared = ProximityManager()

    // false = ① 앱 매핑 + RSSI (테스트) / true = ② 헤더노드 GroupID 광고
    @Published var useHeaderNodeMode = false {
        didSet { rebuildCategories() }
    }
    @Published var isScanning = false
    @Published var nearbyTags: [NearbyTag] = []   // RSSI 내림차순 (앞=가장 가까움)

    private var central: CBCentralManager!
    private let registryKey = "tag_category_map_v1"
    private var categoryMap: [String: ProductCategory] = [:]    // mode1: tagName → category
    private var advCategory: [UUID: ProductCategory] = [:]      // mode2: 광고에서 파싱
    private let companyID: UInt16 = 0xFFFF
    private let pktHeader: UInt8 = 0x01

    var nearestCategory: ProductCategory? { nearbyTags.first?.category }

    private override init() {
        super.init()
        loadRegistry()
        central = CBCentralManager(delegate: self, queue: .main)
    }

    // MARK: - 스캔
    func startScan() {
        guard central.state == .poweredOn else { return }
        nearbyTags.removeAll()
        isScanning = true
        central.scanForPeripherals(
            withServices: [BLEManager.serviceUUID],
            options: [CBCentralManagerScanOptionAllowDuplicatesKey: true]  // RSSI 갱신
        )
        print("📡 근접 스캔 시작")
    }

    func stopScan() {
        central.stopScan()
        isScanning = false
        print("⏹️ 근접 스캔 중지")
    }

    // MARK: - mode1: 카테고리 수동 매핑
    func assign(_ category: ProductCategory, toTagNamed name: String) {
        categoryMap[name] = category
        saveRegistry()
        rebuildCategories()
    }

    // MARK: - 카테고리 해석
    private func resolveCategory(name: String, id: UUID) -> ProductCategory? {
        useHeaderNodeMode ? advCategory[id] : categoryMap[name]
    }

    private func rebuildCategories() {
        nearbyTags = nearbyTags.map {
            var tag = $0
            tag.category = resolveCategory(name: tag.name, id: tag.id)
            return tag
        }
    }

    // mode2: 헤더 광고 [FFFF][0x01][GroupID 2B] → 카테고리
    private func parseHeader(_ data: Data, id: UUID) {
        guard data.count >= 5 else { return }
        let b = [UInt8](data)
        let company = UInt16(b[0]) | (UInt16(b[1]) << 8)
        guard company == companyID, b[2] == pktHeader else { return }
        let groupID = UInt16(b[3]) | (UInt16(b[4]) << 8)
        advCategory[id] = ProductCategory.allCases.first { $0.groupID == groupID }
    }

    // MARK: - 매핑 영속화
    private func saveRegistry() {
        UserDefaults.standard.set(categoryMap.mapValues { $0.rawValue }, forKey: registryKey)
    }
    private func loadRegistry() {
        guard let raw = UserDefaults.standard.dictionary(forKey: registryKey) as? [String: String] else { return }
        categoryMap = raw.compactMapValues { ProductCategory(rawValue: $0) }
    }
}

// MARK: - CBCentralManagerDelegate
extension ProximityManager: CBCentralManagerDelegate {

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state != .poweredOn { isScanning = false }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any],
                        rssi RSSI: NSNumber) {
        let name = (advertisementData[CBAdvertisementDataLocalNameKey] as? String)
            ?? peripheral.name ?? "Unknown"

        if let mfg = advertisementData[CBAdvertisementDataManufacturerDataKey] as? Data {
            parseHeader(mfg, id: peripheral.identifier)
        }

        let category = resolveCategory(name: name, id: peripheral.identifier)
        let tag = NearbyTag(id: peripheral.identifier, name: name,
                            rssi: RSSI.intValue, category: category)

        if let idx = nearbyTags.firstIndex(where: { $0.id == tag.id }) {
            nearbyTags[idx] = tag
        } else {
            nearbyTags.append(tag)
        }
        nearbyTags.sort { $0.rssi > $1.rssi }
    }
}
