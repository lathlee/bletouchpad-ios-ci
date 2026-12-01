import Foundation
import CoreBluetooth

/// BLE 中央设备：扫描并连接安卓外设。
/// 通道1（iPhone → 安卓）FFE1 write：触控坐标/系统动作，9 字节
///   [0]=action [1,2]=x1 [3,4]=y1 [5,6]=x2 [7,8]=y2   坐标 uint16 归一化 0~65535
/// 通道2（安卓 → iPhone）FFE2 notify：目标屏幕信息，6 字节
///   [0]=0xEE 标记 [1]=方向(0竖/1横) [2,3]=宽uint16 [4,5]=高uint16
final class BLEManager: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {

    static let shared = BLEManager()

    private let serviceUUID = CBUUID(string: "FFE0")
    private let writeCharUUID = CBUUID(string: "FFE1")   // 写坐标
    private let infoCharUUID = CBUUID(string: "FFE2")    // 读屏幕信息（notify）

    private var central: CBCentralManager!
    private var peripheral: CBPeripheral?
    private var writeChar: CBCharacteristic?
    private var infoChar: CBCharacteristic?

    /// 连接状态回调
    var onStateChanged: ((String) -> Void)?
    /// 收到目标屏幕信息：方向(0竖/1横)、宽、高（像素）
    var onScreenInfo: ((Int, Int, Int) -> Void)?
    /// 设备名
    var onDeviceName: ((String) -> Void)?

    private override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main)
    }

    // MARK: - 扫描 / 连接
    func startScan() {
        guard central.state == .poweredOn else {
            onStateChanged?("蓝牙未开启")
            return
        }
        onStateChanged?("扫描中…")
        central.scanForPeripherals(withServices: [serviceUUID], options: nil)
    }

    func stopScan() {
        central.stopScan()
    }

    func disconnect() {
        if let p = peripheral { central.cancelPeripheralConnection(p) }
        peripheral = nil
        writeChar = nil
        infoChar = nil
    }

    // MARK: - CBCentralManagerDelegate
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn: onStateChanged?("蓝牙就绪")
        case .poweredOff: onStateChanged?("蓝牙已关闭")
        case .unauthorized: onStateChanged?("无蓝牙权限")
        default: onStateChanged?("蓝牙状态未知")
        }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any],
                        rssi RSSI: NSNumber) {
        let name = peripheral.name ?? "未命名设备"
        onStateChanged?("发现 \(name)，连接中…")
        onDeviceName?(name)
        self.peripheral = peripheral
        peripheral.delegate = self
        central.connect(peripheral, options: nil)
        central.stopScan()
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        onStateChanged?("已连接，发现服务…")
        peripheral.discoverServices([serviceUUID])
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        onStateChanged?("连接失败")
        self.peripheral = nil
    }

    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        onStateChanged?("连接已断开，重连中…")
        writeChar = nil
        infoChar = nil
        self.peripheral = peripheral
        central.connect(peripheral, options: nil)
    }

    // MARK: - CBPeripheralDelegate
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let services = peripheral.services else { return }
        for service in services where service.uuid == serviceUUID {
            peripheral.discoverCharacteristics([writeCharUUID, infoCharUUID], for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard let chars = service.characteristics else { return }
        for c in chars {
            if c.uuid == writeCharUUID {
                writeChar = c
                onStateChanged?("已就绪")
            } else if c.uuid == infoCharUUID {
                infoChar = c
                // 订阅屏幕信息通知；同时先读一次
                if c.properties.contains(.notify) {
                    peripheral.setNotifyValue(true, for: c)
                }
                peripheral.readValue(for: c)
            }
        }
    }

    /// 收到安卓上报的屏幕信息（notify 或 read 回包）
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard characteristic.uuid == infoCharUUID,
              let data = characteristic.value, data.count >= 6 else { return }
        let bytes = [UInt8](data)
        guard bytes[0] == 0xEE else { return }
        let orientation = Int(bytes[1])            // 0=竖屏 1=横屏
        let width = (Int(bytes[2]) << 8) | Int(bytes[3])
        let height = (Int(bytes[4]) << 8) | Int(bytes[5])
        onScreenInfo?(orientation, width, height)
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?) {
        if let e = error {
            print("notify subscribe error: \(e.localizedDescription)")
        }
    }

    // MARK: - 发送触控数据 / 系统动作
    /// - Parameters:
    ///   - action: 动作码（见协议定义）
    ///   - x1,y1: 起点归一化坐标 0~1（相对于目标屏幕）
    ///   - x2,y2: 终点归一化坐标 0~1（滑动用）
    func send(action: UInt8, x1: CGFloat, y1: CGFloat, x2: CGFloat, y2: CGFloat) {
        guard let p = peripheral, let c = writeChar,
              p.state == .connected else { return }

        let ax = UInt16(max(0, min(1, x1)) * 65535)
        let ay = UInt16(max(0, min(1, y1)) * 65535)
        let bx = UInt16(max(0, min(1, x2)) * 65535)
        let by = UInt16(max(0, min(1, y2)) * 65535)

        let bytes: [UInt8] = [
            action,
            UInt8(ax >> 8), UInt8(ax & 0xFF),
            UInt8(ay >> 8), UInt8(ay & 0xFF),
            UInt8(bx >> 8), UInt8(bx & 0xFF),
            UInt8(by >> 8), UInt8(by & 0xFF)
        ]
        p.writeValue(Data(bytes), for: c, type: .withoutResponse)
    }
}
