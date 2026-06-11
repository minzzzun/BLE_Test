//
//  BLEManager.swift
//  BLE_Test
//
//  Created by 김민준 on 6/11/26.
//
//  CoreBluetooth Central. SmartTag(ESP32) 스캔 → 연결 → PRICE characteristic 탐색.
//  규격: mds/01_esp32-ble-spec.md
//

import Foundation
import CoreBluetooth
import Combine

// 연결 단계 상태
enum BLEConnectionState: Equatable {
    case disconnected
    case connecting
    case connected
    case failed(String)
}

// 가격 Write 결과
enum BLEWriteResult: Equatable {
    case success(UInt32)
    case failure(String)
}

class BLEManager: NSObject, ObservableObject {

    static let shared = BLEManager()

    // ── SmartTag BLE 규격 (01_esp32-ble-spec.md) ──
    static let serviceUUID   = CBUUID(string: "4fafc201-1fb5-459e-8fcc-c5c9c331914b")
    static let priceCharUUID = CBUUID(string: "beb5483e-36e1-4688-b7f5-ea07361b26a8")

    // ── 외부로 노출하는 상태 ──
    @Published var isBluetoothOn = false
    @Published var isScanning = false
    @Published var discoveredTags: [DiscoveredTag] = []
    @Published var connectionState: BLEConnectionState = .disconnected
    @Published var connectedTagName: String?
    @Published var writeResult: BLEWriteResult?

    // ── 내부 보관 ──
    private var central: CBCentralManager!
    private var peripherals: [UUID: CBPeripheral] = [:]   // 발견한 실제 peripheral
    private var connectedPeripheral: CBPeripheral?
    private var connectingTagName: String?
    private var priceCharacteristic: CBCharacteristic?
    private var pendingPrice: UInt32?

    private override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main)
    }

    // MARK: - 스캔
    func startScan() {
        guard central.state == .poweredOn else { return }
        discoveredTags.removeAll()
        peripherals.removeAll()
        isScanning = true
        central.scanForPeripherals(withServices: [Self.serviceUUID])
        print("🔍 스캔 시작")
    }

    func stopScan() {
        central.stopScan()
        isScanning = false
        print("⏹️ 스캔 중지")
    }

    // MARK: - 연결
    func connect(to tag: DiscoveredTag) {
        guard let peripheral = peripherals[tag.id] else { return }
        stopScan()
        connectionState = .connecting
        connectingTagName = tag.name
        connectedPeripheral = peripheral
        peripheral.delegate = self
        central.connect(peripheral)
        print("🔗 연결 시도: \(tag.name)")
    }

    func disconnect() {
        guard let p = connectedPeripheral else { return }
        central.cancelPeripheralConnection(p)
    }

    // MARK: - 가격 Write
    // PRICE characteristic 에 uint32 리틀엔디안 4바이트 Write (.withResponse)
    func writePrice(_ price: UInt32) {
        guard let peripheral = connectedPeripheral, let char = priceCharacteristic else {
            writeResult = .failure("연결된 태그가 없습니다")
            return
        }
        var value = price.littleEndian
        let data = Data(bytes: &value, count: 4)
        pendingPrice = price
        peripheral.writeValue(data, for: char, type: .withResponse)
        print("✏️ 가격 Write 요청: \(price)")
    }
}

// MARK: - CBCentralManagerDelegate
extension BLEManager: CBCentralManagerDelegate {

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        isBluetoothOn = (central.state == .poweredOn)
        switch central.state {
        case .poweredOn:  print("🟢 블루투스 ON")
        case .poweredOff: print("🔴 블루투스 OFF")
        default:          print("❓ 블루투스 상태: \(central.state.rawValue)")
        }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any],
                        rssi RSSI: NSNumber) {
        let name = (advertisementData[CBAdvertisementDataLocalNameKey] as? String)
            ?? peripheral.name ?? "Unknown"
        peripherals[peripheral.identifier] = peripheral

        let tag = DiscoveredTag(id: peripheral.identifier, name: name, rssi: RSSI.intValue)
        if let idx = discoveredTags.firstIndex(where: { $0.id == tag.id }) {
            discoveredTags[idx] = tag          // RSSI 갱신
        } else {
            discoveredTags.append(tag)
            print("👀 발견: \(name) (RSSI \(RSSI))")
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        print("✅ 연결됨, 서비스 탐색 시작")
        peripheral.discoverServices([Self.serviceUUID])
    }

    func centralManager(_ central: CBCentralManager,
                        didFailToConnect peripheral: CBPeripheral, error: Error?) {
        connectionState = .failed(error?.localizedDescription ?? "연결 실패")
        print("❌ 연결 실패: \(error?.localizedDescription ?? "")")
    }

    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        connectionState = .disconnected
        connectedTagName = nil
        priceCharacteristic = nil
        connectedPeripheral = nil
        print("🔌 연결 해제")
    }
}

// MARK: - CBPeripheralDelegate
extension BLEManager: CBPeripheralDelegate {

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let services = peripheral.services else { return }
        for service in services where service.uuid == Self.serviceUUID {
            peripheral.discoverCharacteristics([Self.priceCharUUID], for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard let chars = service.characteristics else { return }
        for char in chars where char.uuid == Self.priceCharUUID {
            priceCharacteristic = char
            connectedTagName = connectingTagName
            connectionState = .connected
            print("🎯 PRICE characteristic 준비 완료")
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didWriteValueFor characteristic: CBCharacteristic, error: Error?) {
        if let error = error {
            writeResult = .failure(error.localizedDescription)
            print("❌ Write 실패: \(error.localizedDescription)")
        } else {
            writeResult = .success(pendingPrice ?? 0)
            print("✅ Write 성공: \(pendingPrice ?? 0)")
        }
    }
}
