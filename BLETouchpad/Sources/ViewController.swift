import UIKit
import QuartzCore

/// 滚轮按钮：把触摸开始/结束立即回调给 ViewController。
/// 与 pan 手势识别器配合时设置 delaysTouchesBegan=false / cancelsTouchesInView=false，
/// 保证手指一碰下就展开、一离屏就收起。
private final class ScrollStripView: UIView {
    var onTouchBegan: (() -> Void)?
    var onTouchEnded: (() -> Void)?

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        onTouchBegan?()
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        onTouchEnded?()
    }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        onTouchEnded?()
    }
}

/// iPhone 端：竖屏版。
/// 摇杆居中放大（接近全屏宽），只移动目标端圆点，本身不点击。
/// 点击按钮在摇杆下方靠左；滚轮在屏幕中下方，默认收缩成一个按钮，
/// 手指触碰按钮即从按钮位置向四向伸出十字轨道，离屏自动收起；交叉处无边框、无箭头，外轮廓圆角。
/// 十字轨道：上下滑 = 目标端页面滚动；左右滑 = 目标端光标位置水平滑动。
/// 按住「点击」+ 推摇杆 = 连续拖动；「点击」单独长按 5 秒 = 长按。
class ViewController: UIViewController {

    // MARK: - 动作码（与安卓端一致）
    private let ACT_MOVE: UInt8       = 0
    private let ACT_CLICK: UInt8      = 1
    private let ACT_LONGPRESS: UInt8  = 2
    private let ACT_SWIPE: UInt8      = 3
    private let ACT_BACK: UInt8       = 4
    private let ACT_HOME: UInt8       = 5
    private let ACT_RECENTS: UInt8    = 6
    private let ACT_SCREEN_OFF: UInt8 = 7
    private let ACT_SCREEN_ON: UInt8  = 8
    private let ACT_VOL_UP: UInt8     = 9
    private let ACT_VOL_DOWN: UInt8   = 10
    private let ACT_DRAG_BEGIN: UInt8 = 11
    private let ACT_DRAG_MOVE: UInt8  = 12
    private let ACT_DRAG_END: UInt8   = 13

    private let TAP_BUTTON: UInt8 = 254
    private let LONG_PRESS_SECONDS: TimeInterval = 5.0

    // 主题
    private let theme = UIColor(red: 0.31, green: 0.69, blue: 1.0, alpha: 1.0)
    private let bg = UIColor(red: 0.03, green: 0.06, blue: 0.12, alpha: 1.0)

    // MARK: - UI
    private let logoView = UIView()
    private let statusLabel = UILabel()
    private let deviceLabel = UILabel()
    private let deviceButton = UIButton(type: .system)

    private let joystickBase = UIView()
    private let joystickRing = UIView()
    private let joystickKnob = UIView()
    private let joystickHint = UILabel()

    private let actionRow = UIView()
    private let tapButton: UIButton = UIButton(type: .system)
    private var tapInnerButton: UIButton!

    private let scrollStrip = ScrollStripView()
    private let scrollTrackContainer = UIView()
    private let scrollButtonShape = CAShapeLayer()
    private let scrollTrackH = UIView()
    private let scrollTrackV = UIView()
    private let scrollThumb = UIView()
    private let scrollGlyph = UILabel()
    private let crossLayer = CAShapeLayer()
    private var scrollHeight: NSLayoutConstraint!
    private var scrollWidth: NSLayoutConstraint!
    private var scrollExpandedSize: CGFloat = 48

    private let buttonStack = UIStackView()
    private let morePanel = UIView()
    private let scrollSpeedLabel = UILabel()
    private var volumeMinusButton: UIButton!
    private var volumePlusButton: UIButton!
    private var speedMinusButton: UIButton!
    private var speedPlusButton: UIButton!
    private let joystickSpeedLabel = UILabel()
    private var joystickMinusButton: UIButton!
    private var joystickPlusButton: UIButton!

    // MARK: - 设备选择面板
    private var devicePanel: UIView!
    private var deviceTable: UITableView!
    private var showAllSwitch: UISwitch!
    private var deviceList: [DiscoveredDevice] = []

    private let ble = BLEManager.shared

    // MARK: - 光标 / 摇杆状态
    private var lastCursor: (x: CGFloat, y: CGFloat) = (x: 0.5, y: 0.5)
    private var joystickPanActive = false
    private var joystickValue: CGPoint = .zero
    private var displayLink: CADisplayLink?
    private var lastTickTime: CFTimeInterval = 0

    // MARK: - 点击按钮状态
    private var clickButtonHeld = false
    private var longPressFired = false
    private var dragUsedWhileHeld = false
    private var longPressTimer: Timer?
    private var lastDragSendTime: TimeInterval = 0
    private var dragActive = false

    // MARK: - 滚轮状态
    private let scrollSpeedKey = "bletouchpad.scrollSpeed"
    private let scrollSpeedMigratedKey = "bletouchpad.scrollSpeed.migratedV111"
    private var scrollExpanded = false
    private var scrollPanActive = false
    private var activeScrollPan: UIPanGestureRecognizer?
    private var scrollAccumX: CGFloat = 0
    private var scrollAccumY: CGFloat = 0
    private var lastScrollX: CGFloat = 0
    private var lastScrollY: CGFloat = 0
    private var lastScrollSendTime: TimeInterval = 0

    private var scrollSpeed: CGFloat {
        get {
            let defaults = UserDefaults.standard
            // v1.11 把显示范围从 0.5~1.5x 扩到 0.1~1.5x；旧设置按原倍率迁移，避免升级后突然变速。
            if defaults.object(forKey: scrollSpeedMigratedKey) == nil {
                let old = defaults.object(forKey: scrollSpeedKey) as? Float ?? 0.5
                let oldMultiplier = 0.5 + CGFloat(old)
                let migrated = (oldMultiplier - 0.1) / 1.4
                defaults.set(Float(migrated), forKey: scrollSpeedKey)
                defaults.set(true, forKey: scrollSpeedMigratedKey)
                return max(0, min(1, migrated))
            }
            let v = defaults.object(forKey: scrollSpeedKey) as? Float ?? Float((1.0 - 0.1) / 1.4)
            return max(0, min(1, CGFloat(v)))
        }
        set { UserDefaults.standard.set(Float(newValue), forKey: scrollSpeedKey) }
    }
    private var scrollSpan: CGFloat { 0.20 + scrollSpeed * 0.70 }
    private var scrollThreshold: CGFloat { 48 - scrollSpeed * 24 }
    private var scrollInterval: TimeInterval { 0.42 - scrollSpeed * 0.20 }

    // MARK: - 摇杆速度
    private let joystickSpeedKey = "bletouchpad.joystickSpeed"
    private let joystickSpeedMigratedKey = "bletouchpad.joystickSpeed.migratedV111"
    private var joystickSpeed: CGFloat {
        get {
            let defaults = UserDefaults.standard
            // 旧范围 0.5~1.5x，新范围 0.5~2.0x；保留用户原来的实际倍率。
            if defaults.object(forKey: joystickSpeedMigratedKey) == nil {
                let old = defaults.object(forKey: joystickSpeedKey) as? Float ?? 0.5
                let oldMultiplier = 0.5 + CGFloat(old)
                let migrated = (oldMultiplier - 0.5) / 1.5
                defaults.set(Float(migrated), forKey: joystickSpeedKey)
                defaults.set(true, forKey: joystickSpeedMigratedKey)
                return max(0, min(1, migrated))
            }
            let v = defaults.object(forKey: joystickSpeedKey) as? Float ?? Float((1.0 - 0.5) / 1.5)
            return max(0, min(1, CGFloat(v)))
        }
        set { UserDefaults.standard.set(Float(newValue), forKey: joystickSpeedKey) }
    }
    private var joystickMoveSpeed: CGFloat {
        let multiplier = 0.5 + joystickSpeed * 1.5
        // 高档位用平方曲线，2.0× 时每帧增量达到默认 4 倍，避免 BLE 帧率限制下「看起来没加速」。
        return 0.55 * multiplier * multiplier
    }

    // MARK: - 生命周期
    override func viewDidLoad() {
        super.viewDidLoad()
        print("[BLETouchpad] layout=CROSS_SPREAD_ON_TOUCH_V112 speed=JOYSTICK_FAST_V112 fix=DRAG_CONTINUE_V110")
        view.backgroundColor = bg
        setupUI()
        setupDevicePanel()
        bindBLE()
        ble.startScan()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // 摇杆尺寸是比例约束，运行时才知道确切像素，圆角按实际宽度设置
        joystickBase.layer.cornerRadius = joystickBase.bounds.width / 2
        joystickRing.layer.cornerRadius = joystickRing.bounds.width / 2
        joystickKnob.layer.cornerRadius = joystickKnob.bounds.width / 2
        updateScrollTrackSizeIfNeeded()
        updateCrossShape()
    }

    /// 轨道容器始终保持「四按钮总宽」的大尺寸，只用 transform 从中心 48pt 按钮缩放伸出。
    private func updateScrollTrackSizeIfNeeded() {
        guard scrollWidth != nil, scrollHeight != nil else { return }
        let buttonsWidth = buttonStack.bounds.width > 0 ? buttonStack.bounds.width : view.bounds.width - 32
        let size = max(120, min(buttonsWidth, view.bounds.width - 32))
        guard abs(scrollExpandedSize - size) > 0.5 else { return }
        scrollExpandedSize = size
        scrollWidth.constant = size
        scrollHeight.constant = size
        updateScrollTransform(animated: false)
    }

    private func updateScrollTransform(animated: Bool) {
        if scrollExpanded { scrollTrackContainer.isHidden = false }
        let scale = scrollExpanded ? 1.0 : 48.0 / scrollExpandedSize
        let changes = {
            self.scrollTrackContainer.transform = CGAffineTransform(scaleX: scale, y: scale)
            self.scrollTrackContainer.alpha = self.scrollExpanded ? 1 : 0
            self.scrollButtonShape.opacity = self.scrollExpanded ? 0 : 1
        }
        if animated {
            UIView.animate(withDuration: 0.16, animations: changes) { _ in
                if !self.scrollExpanded { self.scrollTrackContainer.isHidden = true }
            }
        } else {
            changes()
            self.scrollTrackContainer.isHidden = !scrollExpanded
        }
    }

    /// 用一条闭合路径画十字外轮廓：单一描边，交叉处自然没有内部边框。
    /// 收起时退化为圆角小方块，展开时横臂竖臂等长。
    private func updateCrossShape() {
        let b = scrollTrackContainer.bounds
        guard b.width > 1, b.height > 1 else { return }
        crossLayer.frame = b
        let path: UIBezierPath
        if b.width < 80 {
            path = UIBezierPath(roundedRect: b, cornerRadius: 10)
        } else {
            let a: CGFloat = 24
            let cx = b.midX, cy = b.midY
            let points: [CGPoint] = [
                CGPoint(x: cx - a, y: 0),
                CGPoint(x: cx + a, y: 0),
                CGPoint(x: cx + a, y: cy - a),
                CGPoint(x: b.width, y: cy - a),
                CGPoint(x: b.width, y: cy + a),
                CGPoint(x: cx + a, y: cy + a),
                CGPoint(x: cx + a, y: b.height),
                CGPoint(x: cx - a, y: b.height),
                CGPoint(x: cx - a, y: cy + a),
                CGPoint(x: 0, y: cy + a),
                CGPoint(x: 0, y: cy - a),
                CGPoint(x: cx - a, y: cy - a)
            ]
            // 单一闭合外轮廓：外角和内侧凹角统一圆角，交叉处仍然没有内部边框。
            path = roundedPolygonPath(points, radius: 10)
        }
        crossLayer.path = path.cgPath
    }

    /// 对任意多边形顶点做圆角；同时支持十字的凸角与凹角。
    private func roundedPolygonPath(_ points: [CGPoint], radius: CGFloat) -> UIBezierPath {
        let path = UIBezierPath()
        guard points.count >= 3 else { return path }
        for i in points.indices {
            let prev = points[(i - 1 + points.count) % points.count]
            let cur = points[i]
            let next = points[(i + 1) % points.count]
            let ux = Double(prev.x - cur.x), uy = Double(prev.y - cur.y)
            let wx = Double(next.x - cur.x), wy = Double(next.y - cur.y)
            let lu = hypot(ux, uy), lw = hypot(wx, wy)
            guard lu > 0.01, lw > 0.01 else { continue }
            let nx = ux / lu, ny = uy / lu
            let mx = wx / lw, my = wy / lw
            let dot = max(-1.0, min(1.0, nx * mx + ny * my))
            let phi = acos(dot)
            let cross = nx * my - ny * mx
            // 顺时针外轮廓：cross<0 为凸角，cross>0 为凹角；凹角切点距离取负。
            let signedTan = tan(phi / 2) * (cross < 0 ? 1.0 : -1.0)
            guard abs(signedTan) > 0.0001 else { continue }
            var d = Double(radius) / signedTan
            let maxD = min(lu, lw) / 2
            d = max(-maxD, min(maxD, d))
            let p1 = CGPoint(x: cur.x + CGFloat(nx * d), y: cur.y + CGFloat(ny * d))
            let p2 = CGPoint(x: cur.x + CGFloat(mx * d), y: cur.y + CGFloat(my * d))
            if i == 0 { path.move(to: p1) } else { path.addLine(to: p1) }
            path.addQuadCurve(to: p2, controlPoint: cur)
        }
        path.close()
        return path
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        invalidateJoystickLoop()
    }

    deinit { invalidateJoystickLoop() }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if #available(iOS 16.0, *) {
            setNeedsUpdateOfSupportedInterfaceOrientations()
            if let scene = view.window?.windowScene {
                scene.requestGeometryUpdate(.iOS(interfaceOrientations: .portrait))
            }
        }
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation { .portrait }
    override var shouldAutorotate: Bool { false }

    // MARK: - BLE 回调
    private func bindBLE() {
        ble.onStateChanged = { [weak self] text in
            DispatchQueue.main.async { self?.statusLabel.text = "● " + text }
        }
        ble.onDeviceName = { [weak self] name in
            DispatchQueue.main.async { self?.deviceLabel.text = "目标：" + name }
        }
        ble.onDevicesChanged = { [weak self] list in
            DispatchQueue.main.async {
                self?.deviceList = list
                self?.deviceTable?.reloadData()
            }
        }
        ble.onScreenInfo = { [weak self] orientation, w, h in
            DispatchQueue.main.async {
                guard let self = self, w > 0, h > 0 else { return }
                self.deviceLabel.text = String(format: "目标：%d×%d %@", w, h,
                                               orientation == 1 ? "横屏" : "竖屏")
            }
        }
    }

    // MARK: - 搭建界面（竖屏）
    private func setupUI() {
        statusLabel.text = "● 初始化…"
        statusLabel.textColor = theme
        statusLabel.font = .systemFont(ofSize: 13, weight: .medium)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusLabel)

        deviceLabel.text = "目标：未连接"
        deviceLabel.textColor = .lightGray
        deviceLabel.font = .systemFont(ofSize: 12)
        deviceLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(deviceLabel)

        deviceButton.setTitle("选择设备", for: .normal)
        deviceButton.setTitleColor(theme, for: .normal)
        deviceButton.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
        deviceButton.layer.borderWidth = 1
        deviceButton.layer.borderColor = theme.cgColor
        deviceButton.layer.cornerRadius = 7
        deviceButton.translatesAutoresizingMaskIntoConstraints = false
        deviceButton.addTarget(self, action: #selector(openDevicePanel), for: .touchUpInside)
        view.addSubview(deviceButton)

        setupTopLogo()
        NSLayoutConstraint.activate([
            statusLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            statusLabel.leadingAnchor.constraint(equalTo: logoView.trailingAnchor, constant: 8),
            statusLabel.trailingAnchor.constraint(lessThanOrEqualTo: deviceButton.leadingAnchor, constant: -12),
            deviceLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 4),
            deviceLabel.leadingAnchor.constraint(equalTo: statusLabel.leadingAnchor),
            deviceLabel.trailingAnchor.constraint(lessThanOrEqualTo: deviceButton.leadingAnchor, constant: -12),
            deviceButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 6),
            deviceButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            deviceButton.widthAnchor.constraint(equalToConstant: 88),
            deviceButton.heightAnchor.constraint(equalToConstant: 32)
        ])

        // 摇杆：接近全屏宽，居中，紧贴状态区下方
        joystickBase.backgroundColor = UIColor(red: 0.04, green: 0.10, blue: 0.18, alpha: 1.0)
        joystickBase.layer.borderWidth = 2.5
        joystickBase.layer.borderColor = theme.cgColor
        joystickBase.isUserInteractionEnabled = true
        joystickBase.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(joystickBase)

        joystickRing.backgroundColor = .clear
        joystickRing.layer.borderWidth = 2
        joystickRing.layer.borderColor = UIColor(red: 0.11, green: 0.24, blue: 0.36, alpha: 1.0).cgColor
        joystickRing.isUserInteractionEnabled = false
        joystickRing.translatesAutoresizingMaskIntoConstraints = false
        joystickBase.addSubview(joystickRing)

        joystickKnob.backgroundColor = theme
        joystickKnob.layer.borderWidth = 2
        joystickKnob.layer.borderColor = bg.cgColor
        joystickKnob.isUserInteractionEnabled = false
        joystickKnob.translatesAutoresizingMaskIntoConstraints = false
        joystickBase.addSubview(joystickKnob)

        joystickHint.text = "摇杆 · 松开复位"
        joystickHint.textColor = .lightGray
        joystickHint.font = .systemFont(ofSize: 11)
        joystickHint.textAlignment = .center
        joystickHint.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(joystickHint)

        NSLayoutConstraint.activate([
            joystickBase.topAnchor.constraint(equalTo: deviceLabel.bottomAnchor, constant: 12),
            joystickBase.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            joystickBase.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.82),
            joystickBase.heightAnchor.constraint(equalTo: joystickBase.widthAnchor),

            joystickRing.centerXAnchor.constraint(equalTo: joystickBase.centerXAnchor),
            joystickRing.centerYAnchor.constraint(equalTo: joystickBase.centerYAnchor),
            joystickRing.widthAnchor.constraint(equalTo: joystickBase.widthAnchor, multiplier: 0.44),
            joystickRing.heightAnchor.constraint(equalTo: joystickRing.widthAnchor),

            joystickKnob.centerXAnchor.constraint(equalTo: joystickBase.centerXAnchor),
            joystickKnob.centerYAnchor.constraint(equalTo: joystickBase.centerYAnchor),
            joystickKnob.widthAnchor.constraint(equalToConstant: 56),
            joystickKnob.heightAnchor.constraint(equalToConstant: 56),

            joystickHint.topAnchor.constraint(equalTo: joystickBase.bottomAnchor, constant: 4),
            joystickHint.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        let pan = UIPanGestureRecognizer(target: self, action: #selector(joystickPanned(_:)))
        pan.minimumNumberOfTouches = 1
        pan.maximumNumberOfTouches = 1
        joystickBase.addGestureRecognizer(pan)

        // 点击 + 滚轮 这一行，紧跟摇杆提示下方
        actionRow.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(actionRow)
        NSLayoutConstraint.activate([
            actionRow.topAnchor.constraint(equalTo: joystickHint.bottomAnchor, constant: 8),
            actionRow.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            actionRow.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            actionRow.heightAnchor.constraint(equalToConstant: 56)
        ])

        setupTapButton()
        setupScrollStrip()

        // 底部四个按钮横排，沉底
        buttonStack.axis = .horizontal
        buttonStack.distribution = .fillEqually
        buttonStack.spacing = 8
        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(buttonStack)
        let items: [(String, String, UInt8)] = [
            ("↩", "返回", ACT_BACK), ("⌂", "主页", ACT_HOME),
            ("▤", "多任务", ACT_RECENTS), ("⋯", "更多", 255)
        ]
        for (icon, title, action) in items {
            buttonStack.addArrangedSubview(makeButton(icon: icon, title: title, action: action))
        }
        NSLayoutConstraint.activate([
            buttonStack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            buttonStack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            buttonStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            buttonStack.heightAnchor.constraint(equalToConstant: 48)
        ])

        setupMorePanel()
    }

    private func setupTopLogo() {
        logoView.translatesAutoresizingMaskIntoConstraints = false
        logoView.backgroundColor = theme.withAlphaComponent(0.16)
        logoView.layer.borderWidth = 1
        logoView.layer.borderColor = theme.cgColor
        logoView.layer.cornerRadius = 5
        view.addSubview(logoView)
        let dot = UIView()
        dot.translatesAutoresizingMaskIntoConstraints = false
        dot.layer.cornerRadius = 3
        dot.backgroundColor = theme
        logoView.addSubview(dot)
        NSLayoutConstraint.activate([
            logoView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            logoView.topAnchor.constraint(equalTo: statusLabel.topAnchor),
            logoView.widthAnchor.constraint(equalToConstant: 18),
            logoView.heightAnchor.constraint(equalToConstant: 18),
            dot.centerXAnchor.constraint(equalTo: logoView.centerXAnchor),
            dot.centerYAnchor.constraint(equalTo: logoView.centerYAnchor),
            dot.widthAnchor.constraint(equalToConstant: 6),
            dot.heightAnchor.constraint(equalToConstant: 6)
        ])
    }

    // MARK: - 摇杆（手指跟随）
    @objc private func joystickPanned(_ gr: UIPanGestureRecognizer) {
        func updateKnob() {
            let loc = gr.location(in: joystickBase)
            let center = CGPoint(x: joystickBase.bounds.midX, y: joystickBase.bounds.midY)
            let maxR = joystickBase.bounds.width / 2 - 34
            var offset = CGSize(width: loc.x - center.x, height: loc.y - center.y)
            let dist = hypot(offset.width, offset.height)
            if dist > maxR {
                offset.width = offset.width / dist * maxR
                offset.height = offset.height / dist * maxR
            }
            joystickKnob.transform = CGAffineTransform(translationX: offset.width, y: offset.height)
            joystickValue = CGPoint(x: offset.width / maxR, y: -offset.height / maxR)
        }
        switch gr.state {
        case .began:
            joystickPanActive = true
            if clickButtonHeld {
                dragUsedWhileHeld = true
                dragActive = true
                longPressTimer?.invalidate()
                // 通知安卓开始一个「按住不放」的连续 stroke
                ble.send(action: ACT_DRAG_BEGIN,
                         x1: lastCursor.x, y1: lastCursor.y,
                         x2: lastCursor.x, y2: lastCursor.y)
                lastDragSendTime = Date().timeIntervalSince1970
            }
            updateKnob()
            startJoystickLoop()
        case .changed:
            updateKnob()
        case .ended, .cancelled, .failed:
            finishDrag()
            joystickPanActive = false
            joystickValue = .zero
            UIView.animate(withDuration: 0.18) { self.joystickKnob.transform = .identity }
            displayLink?.isPaused = true
        @unknown default: break
        }
    }

    private func startJoystickLoop() {
        if displayLink == nil {
            let link = CADisplayLink(target: self, selector: #selector(joystickTick(_:)))
            link.add(to: .main, forMode: .common)
            displayLink = link
        }
        displayLink?.isPaused = false
        lastTickTime = CACurrentMediaTime()
    }

    private func invalidateJoystickLoop() {
        displayLink?.invalidate()
        displayLink = nil
    }

    @objc private func joystickTick(_ link: CADisplayLink) {
        guard joystickPanActive else { link.isPaused = true; return }
        let dt = min(0.05, link.timestamp - lastTickTime)
        lastTickTime = link.timestamp
        guard abs(joystickValue.x) > 0.02 || abs(joystickValue.y) > 0.02 else { return }

        let speed = joystickMoveSpeed
        lastCursor.x = max(0, min(1, lastCursor.x + joystickValue.x * speed * CGFloat(dt)))
        lastCursor.y = max(0, min(1, lastCursor.y - joystickValue.y * speed * CGFloat(dt)))

        // 圆点始终只由 ACT_MOVE 更新；拖动时不再发增量小 SWIPE，
        // 避免多个短手势互相取消，也避免圆点在起点/终点之间来回跳。
        sendCursorMove()
        if dragActive {
            let now = Date().timeIntervalSince1970
            if now - lastDragSendTime > 0.09 {
                ble.send(action: ACT_DRAG_MOVE, x1: 0, y1: 0,
                         x2: lastCursor.x, y2: lastCursor.y)
                lastDragSendTime = now
            }
        }
    }

    /// 结束拖动：通知安卓把最后一个 stroke 收尾（willContinue=false）。
    private func finishDrag() {
        guard dragActive else { return }
        dragActive = false
        ble.send(action: ACT_DRAG_END, x1: 0, y1: 0,
                 x2: lastCursor.x, y2: lastCursor.y)
    }

    // MARK: - 点击按钮（单击 / 5 秒长按）
    private func setupTapButton() {
        let b = makeButton(icon: "◎", title: "点击", action: TAP_BUTTON)
        b.tag = Int(TAP_BUTTON)
        b.translatesAutoresizingMaskIntoConstraints = false
        b.addTarget(self, action: #selector(clickButtonDown), for: .touchDown)
        b.addTarget(self, action: #selector(clickButtonUp), for: .touchUpInside)
        b.addTarget(self, action: #selector(clickButtonCancel), for: .touchUpOutside)
        b.addTarget(self, action: #selector(clickButtonCancel), for: .touchCancel)
        tapInnerButton = b
        tapButton.addSubview(b)
        tapButton.translatesAutoresizingMaskIntoConstraints = false
        // 必须先加入视图层级，才能激活引用 actionRow 的约束，否则启动时直接崩溃
        actionRow.addSubview(tapButton)
        NSLayoutConstraint.activate([
            b.leadingAnchor.constraint(equalTo: tapButton.leadingAnchor),
            b.trailingAnchor.constraint(equalTo: tapButton.trailingAnchor),
            b.topAnchor.constraint(equalTo: tapButton.topAnchor),
            b.bottomAnchor.constraint(equalTo: tapButton.bottomAnchor),
            // 点击按钮靠左移，给中间的十字轨道让出位置
            tapButton.leadingAnchor.constraint(equalTo: actionRow.leadingAnchor, constant: 8),
            tapButton.centerYAnchor.constraint(equalTo: actionRow.centerYAnchor),
            tapButton.widthAnchor.constraint(equalToConstant: 100),
            tapButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    @objc private func clickButtonDown() {
        clickButtonHeld = true
        longPressFired = false
        dragUsedWhileHeld = false
        dragActive = false
        longPressTimer?.invalidate()
        longPressTimer = Timer.scheduledTimer(withTimeInterval: LONG_PRESS_SECONDS,
                                              repeats: false) { [weak self] _ in
            guard let self = self, self.clickButtonHeld, !self.dragUsedWhileHeld else { return }
            self.longPressFired = true
            self.sendActionAtCursor(self.ACT_LONGPRESS)
            self.flash(self.tapButton)
        }
    }

    @objc private func clickButtonUp() {
        longPressTimer?.invalidate()
        finishDrag()
        if clickButtonHeld && !longPressFired && !dragUsedWhileHeld {
            sendActionAtCursor(ACT_CLICK)
            flash(tapButton)
        }
        clickButtonHeld = false
        longPressFired = false
        dragUsedWhileHeld = false
    }

    @objc private func clickButtonCancel() {
        longPressTimer?.invalidate()
        finishDrag()
        clickButtonHeld = false
        longPressFired = false
        dragUsedWhileHeld = false
    }

    // MARK: - 滚轮（四向等长十字轨道）
    private func setupScrollStrip() {
        scrollStrip.backgroundColor = .clear
        scrollStrip.clipsToBounds = false
        scrollStrip.isUserInteractionEnabled = true
        scrollStrip.translatesAutoresizingMaskIntoConstraints = false

        // 固定的 48pt 按钮底板：展开时淡出，收起时显示。
        scrollButtonShape.frame = CGRect(x: 0, y: 0, width: 48, height: 48)
        scrollButtonShape.fillColor = UIColor(red: 0.05, green: 0.13, blue: 0.22, alpha: 1.0).cgColor
        scrollButtonShape.strokeColor = theme.cgColor
        scrollButtonShape.lineWidth = 1.5
        scrollButtonShape.path = UIBezierPath(roundedRect: CGRect(x: 0.75, y: 0.75, width: 46.5, height: 46.5), cornerRadius: 10).cgPath
        scrollStrip.layer.addSublayer(scrollButtonShape)

        // 直接挂在 view 上，展开后整条十字都能接收触摸，不受 actionRow 高度限制
        view.addSubview(scrollStrip)

        // 独立的大尺寸轨道容器：始终以按钮中心为中心，收起时缩到 48pt。
        scrollTrackContainer.backgroundColor = .clear
        scrollTrackContainer.clipsToBounds = false
        scrollTrackContainer.isUserInteractionEnabled = true
        scrollTrackContainer.translatesAutoresizingMaskIntoConstraints = false
        scrollTrackContainer.isHidden = true
        scrollStrip.addSubview(scrollTrackContainer)

        // 一条闭合路径描边：交叉处自然没有内部边框，也不需要方向箭头
        crossLayer.fillColor = UIColor(red: 0.05, green: 0.13, blue: 0.22, alpha: 1.0).cgColor
        crossLayer.strokeColor = theme.cgColor
        crossLayer.lineWidth = 1.5
        scrollTrackContainer.layer.addSublayer(crossLayer)

        scrollTrackH.backgroundColor = UIColor(red: 0.11, green: 0.24, blue: 0.36, alpha: 1.0)
        scrollTrackH.layer.cornerRadius = 6
        scrollTrackH.isHidden = true
        scrollTrackH.translatesAutoresizingMaskIntoConstraints = false
        scrollTrackContainer.addSubview(scrollTrackH)

        scrollTrackV.backgroundColor = UIColor(red: 0.11, green: 0.24, blue: 0.36, alpha: 1.0)
        scrollTrackV.layer.cornerRadius = 6
        scrollTrackV.isHidden = true
        scrollTrackV.translatesAutoresizingMaskIntoConstraints = false
        scrollTrackContainer.addSubview(scrollTrackV)

        scrollThumb.backgroundColor = theme
        scrollThumb.layer.cornerRadius = 9
        scrollThumb.isHidden = true
        scrollThumb.translatesAutoresizingMaskIntoConstraints = false
        scrollTrackContainer.addSubview(scrollThumb)

        scrollGlyph.text = "滚轮"
        scrollGlyph.textColor = theme
        scrollGlyph.font = .systemFont(ofSize: 11, weight: .medium)
        scrollGlyph.textAlignment = .center
        scrollGlyph.translatesAutoresizingMaskIntoConstraints = false
        scrollStrip.addSubview(scrollGlyph)

        scrollWidth = scrollTrackContainer.widthAnchor.constraint(equalToConstant: 48)
        scrollHeight = scrollTrackContainer.heightAnchor.constraint(equalToConstant: 48)
        NSLayoutConstraint.activate([
            scrollStrip.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            // 固定按钮位置；展开轨道以这个中心向四向伸出
            scrollStrip.centerYAnchor.constraint(equalTo: actionRow.centerYAnchor, constant: 60),
            scrollStrip.widthAnchor.constraint(equalToConstant: 48),
            scrollStrip.heightAnchor.constraint(equalToConstant: 48),
            scrollTrackContainer.centerXAnchor.constraint(equalTo: scrollStrip.centerXAnchor),
            scrollTrackContainer.centerYAnchor.constraint(equalTo: scrollStrip.centerYAnchor),
            scrollWidth,
            scrollHeight,
            scrollTrackH.centerXAnchor.constraint(equalTo: scrollTrackContainer.centerXAnchor),
            scrollTrackH.centerYAnchor.constraint(equalTo: scrollTrackContainer.centerYAnchor),
            scrollTrackH.widthAnchor.constraint(equalTo: scrollTrackContainer.widthAnchor, constant: -16),
            scrollTrackH.heightAnchor.constraint(equalToConstant: 12),
            scrollTrackV.centerXAnchor.constraint(equalTo: scrollTrackContainer.centerXAnchor),
            scrollTrackV.centerYAnchor.constraint(equalTo: scrollTrackContainer.centerYAnchor),
            scrollTrackV.widthAnchor.constraint(equalToConstant: 12),
            scrollTrackV.heightAnchor.constraint(equalTo: scrollTrackContainer.heightAnchor, constant: -16),
            scrollThumb.centerXAnchor.constraint(equalTo: scrollTrackContainer.centerXAnchor),
            scrollThumb.centerYAnchor.constraint(equalTo: scrollTrackContainer.centerYAnchor),
            scrollThumb.widthAnchor.constraint(equalToConstant: 28),
            scrollThumb.heightAnchor.constraint(equalToConstant: 28),
            scrollGlyph.centerXAnchor.constraint(equalTo: scrollStrip.centerXAnchor),
            scrollGlyph.centerYAnchor.constraint(equalTo: scrollStrip.centerYAnchor)
        ])

        scrollStrip.onTouchBegan = { [weak self] in
            self?.setScrollExpanded(true)
        }
        scrollStrip.onTouchEnded = { [weak self] in
            self?.setScrollExpanded(false)
        }

        let pan = UIPanGestureRecognizer(target: self, action: #selector(scrollStripPanned(_:)))
        pan.minimumNumberOfTouches = 1
        pan.maximumNumberOfTouches = 1
        pan.delaysTouchesBegan = false
        pan.cancelsTouchesInView = false
        scrollStrip.addGestureRecognizer(pan)
    }

    private func setScrollExpanded(_ expanded: Bool) {
        scrollExpanded = expanded
        scrollGlyph.isHidden = expanded
        scrollTrackH.isHidden = !expanded
        scrollTrackV.isHidden = !expanded
        scrollThumb.isHidden = !expanded
        if !expanded {
            scrollThumb.transform = .identity
            scrollPanActive = false
            activeScrollPan = nil
            scrollAccumX = 0
            scrollAccumY = 0
        }
        updateScrollTransform(animated: true)
    }

    /// 滑块只沿位移较大的那根轴移动，四向可达且不会跑到十字外的空白区。
    private func updateScrollThumb(to locationInStrip: CGPoint) {
        let b = scrollTrackContainer.bounds
        let halfArm: CGFloat = 24
        let maxX = max(0, b.width / 2 - halfArm)
        let maxY = max(0, b.height / 2 - halfArm)
        var dx = locationInStrip.x - b.midX
        var dy = locationInStrip.y - b.midY
        if abs(dx) >= abs(dy) { dy = 0 } else { dx = 0 }
        dx = max(-maxX, min(maxX, dx))
        dy = max(-maxY, min(maxY, dy))
        scrollThumb.transform = CGAffineTransform(translationX: dx, y: dy)
    }

    @objc private func scrollStripPanned(_ gr: UIPanGestureRecognizer) {
        switch gr.state {
        case .began:
            // 展开由 ScrollStripView.touchesBegan 立即触发，不等 pan 移动阈值。
            scrollPanActive = true
            activeScrollPan = gr
            // 位移用 view 坐标系累积，不受展开动画改变 bounds 的影响
            let t = gr.translation(in: view)
            lastScrollX = t.x
            lastScrollY = t.y
            scrollAccumX = 0
            scrollAccumY = 0
        case .changed:
            let t = gr.translation(in: view)
            let dx = t.x - lastScrollX
            let dy = t.y - lastScrollY
            lastScrollX = t.x
            lastScrollY = t.y
            updateScrollThumb(to: gr.location(in: scrollTrackContainer))
            let now = Date().timeIntervalSince1970
            if abs(dy) >= abs(dx) {
                scrollAccumY += dy
                scrollAccumX = 0
                if abs(scrollAccumY) >= scrollThreshold && now - lastScrollSendTime > scrollInterval {
                    sendScrollSwipe(up: scrollAccumY < 0)
                    scrollAccumY = 0
                    lastScrollSendTime = now
                }
            } else {
                scrollAccumX += dx
                scrollAccumY = 0
                if abs(scrollAccumX) >= scrollThreshold && now - lastScrollSendTime > scrollInterval {
                    sendHorizontalSwipe(left: scrollAccumX < 0)
                    scrollAccumX = 0
                    lastScrollSendTime = now
                }
            }
        case .ended, .cancelled, .failed:
            let now = Date().timeIntervalSince1970
            if abs(scrollAccumY) >= scrollThreshold * 0.5 && now - lastScrollSendTime > 0.15 {
                sendScrollSwipe(up: scrollAccumY < 0)
            } else if abs(scrollAccumX) >= scrollThreshold * 0.5 && now - lastScrollSendTime > 0.15 {
                sendHorizontalSwipe(left: scrollAccumX < 0)
            }
            scrollPanActive = false
            activeScrollPan = nil
            scrollAccumX = 0
            scrollAccumY = 0
            lastScrollX = 0
            lastScrollY = 0
            scrollThumb.transform = .identity
            // 真正收起由 ScrollStripView 的 touchesEnded/touchesCancelled 负责。
        @unknown default: break
        }
    }

    private func sendScrollSwipe(up: Bool) {
        let x = lastCursor.x
        let span = scrollSpan
        let upper = min(0.98, lastCursor.y + span)
        let lower = max(0.02, lastCursor.y - span)
        ble.send(action: ACT_SWIPE, x1: x, y1: up ? upper : lower,
                 x2: x, y2: up ? lower : upper)
    }

    /// 左右滑：以当前光标位置为中心，在目标端做一次水平滑动（x 变化、y 不变）。
    private func sendHorizontalSwipe(left: Bool) {
        let y = lastCursor.y
        let span = scrollSpan
        let l = max(0.02, lastCursor.x - span)
        let r = min(0.98, lastCursor.x + span)
        ble.send(action: ACT_SWIPE, x1: left ? r : l, y1: y,
                 x2: left ? l : r, y2: y)
    }

    // MARK: - 更多面板
    private func setupMorePanel() {
        morePanel.backgroundColor = UIColor(red: 0.05, green: 0.11, blue: 0.20, alpha: 1)
        morePanel.layer.borderWidth = 1
        morePanel.layer.borderColor = theme.cgColor
        morePanel.layer.cornerRadius = 10
        morePanel.isHidden = true
        morePanel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(morePanel)

        var prev: UIView? = nil
        // 熄屏 / 亮屏横向并排，各自带按钮框
        let screenRow = UIStackView()
        screenRow.axis = .horizontal
        screenRow.distribution = .fillEqually
        screenRow.spacing = 8
        screenRow.translatesAutoresizingMaskIntoConstraints = false
        morePanel.addSubview(screenRow)
        for (title, action) in [("◐ 熄屏", ACT_SCREEN_OFF), ("☀ 亮屏", ACT_SCREEN_ON)] {
            let b = UIButton(type: .system)
            b.setTitle(title, for: .normal)
            b.setTitleColor(theme, for: .normal)
            b.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
            b.backgroundColor = theme.withAlphaComponent(0.08)
            b.layer.borderWidth = 1
            b.layer.borderColor = theme.cgColor
            b.layer.cornerRadius = 6
            b.tag = Int(action)
            b.addTarget(self, action: #selector(moreTapped(_:)), for: .touchUpInside)
            screenRow.addArrangedSubview(b)
        }
        NSLayoutConstraint.activate([
            screenRow.leadingAnchor.constraint(equalTo: morePanel.leadingAnchor, constant: 8),
            screenRow.trailingAnchor.constraint(equalTo: morePanel.trailingAnchor, constant: -8),
            screenRow.topAnchor.constraint(equalTo: morePanel.topAnchor, constant: 6),
            screenRow.heightAnchor.constraint(equalToConstant: 30)
        ])
        prev = screenRow

        // 音量行
        let volumeLabel = UILabel()
        volumeLabel.text = "音量"
        volumeLabel.textColor = .lightGray
        volumeLabel.font = .systemFont(ofSize: 12)
        volumeLabel.translatesAutoresizingMaskIntoConstraints = false
        morePanel.addSubview(volumeLabel)
        volumeMinusButton = makeStepButton("−")
        volumeMinusButton.tag = Int(ACT_VOL_DOWN)
        volumeMinusButton.addTarget(self, action: #selector(moreTapped(_:)), for: .touchUpInside)
        morePanel.addSubview(volumeMinusButton)
        volumePlusButton = makeStepButton("+")
        volumePlusButton.tag = Int(ACT_VOL_UP)
        volumePlusButton.addTarget(self, action: #selector(moreTapped(_:)), for: .touchUpInside)
        morePanel.addSubview(volumePlusButton)
        NSLayoutConstraint.activate([
            volumeMinusButton.leadingAnchor.constraint(equalTo: morePanel.leadingAnchor, constant: 8),
            volumeMinusButton.topAnchor.constraint(equalTo: prev!.bottomAnchor, constant: 8),
            volumeMinusButton.widthAnchor.constraint(equalToConstant: 28),
            volumeMinusButton.heightAnchor.constraint(equalToConstant: 28),
            volumeLabel.centerXAnchor.constraint(equalTo: morePanel.centerXAnchor),
            volumeLabel.centerYAnchor.constraint(equalTo: volumeMinusButton.centerYAnchor),
            volumePlusButton.trailingAnchor.constraint(equalTo: morePanel.trailingAnchor, constant: -8),
            volumePlusButton.centerYAnchor.constraint(equalTo: volumeMinusButton.centerYAnchor),
            volumePlusButton.widthAnchor.constraint(equalToConstant: 28),
            volumePlusButton.heightAnchor.constraint(equalToConstant: 28)
        ])
        prev = volumeMinusButton

        // 滚轮速度行
        scrollSpeedLabel.textColor = .lightGray
        scrollSpeedLabel.font = .systemFont(ofSize: 12)
        scrollSpeedLabel.translatesAutoresizingMaskIntoConstraints = false
        morePanel.addSubview(scrollSpeedLabel)
        speedMinusButton = makeStepButton("−")
        speedMinusButton.tag = 0
        speedMinusButton.addTarget(self, action: #selector(scrollSpeedStep(_:)), for: .touchUpInside)
        morePanel.addSubview(speedMinusButton)
        speedPlusButton = makeStepButton("+")
        speedPlusButton.tag = 1
        speedPlusButton.addTarget(self, action: #selector(scrollSpeedStep(_:)), for: .touchUpInside)
        morePanel.addSubview(speedPlusButton)
        updateScrollSpeedLabel()
        NSLayoutConstraint.activate([
            speedMinusButton.leadingAnchor.constraint(equalTo: morePanel.leadingAnchor, constant: 8),
            speedMinusButton.topAnchor.constraint(equalTo: prev!.bottomAnchor, constant: 8),
            speedMinusButton.widthAnchor.constraint(equalToConstant: 28),
            speedMinusButton.heightAnchor.constraint(equalToConstant: 28),
            scrollSpeedLabel.centerXAnchor.constraint(equalTo: morePanel.centerXAnchor),
            scrollSpeedLabel.centerYAnchor.constraint(equalTo: speedMinusButton.centerYAnchor),
            speedPlusButton.trailingAnchor.constraint(equalTo: morePanel.trailingAnchor, constant: -8),
            speedPlusButton.centerYAnchor.constraint(equalTo: speedMinusButton.centerYAnchor),
            speedPlusButton.widthAnchor.constraint(equalToConstant: 28),
            speedPlusButton.heightAnchor.constraint(equalToConstant: 28)
        ])
        prev = speedMinusButton

        // 摇杆速度行
        joystickSpeedLabel.textColor = .lightGray
        joystickSpeedLabel.font = .systemFont(ofSize: 12)
        joystickSpeedLabel.translatesAutoresizingMaskIntoConstraints = false
        morePanel.addSubview(joystickSpeedLabel)
        joystickMinusButton = makeStepButton("−")
        joystickMinusButton.tag = 0
        joystickMinusButton.addTarget(self, action: #selector(joystickSpeedStep(_:)), for: .touchUpInside)
        morePanel.addSubview(joystickMinusButton)
        joystickPlusButton = makeStepButton("+")
        joystickPlusButton.tag = 1
        joystickPlusButton.addTarget(self, action: #selector(joystickSpeedStep(_:)), for: .touchUpInside)
        morePanel.addSubview(joystickPlusButton)
        updateJoystickSpeedLabel()
        NSLayoutConstraint.activate([
            joystickMinusButton.leadingAnchor.constraint(equalTo: morePanel.leadingAnchor, constant: 8),
            joystickMinusButton.topAnchor.constraint(equalTo: prev!.bottomAnchor, constant: 8),
            joystickMinusButton.widthAnchor.constraint(equalToConstant: 28),
            joystickMinusButton.heightAnchor.constraint(equalToConstant: 28),
            joystickSpeedLabel.centerXAnchor.constraint(equalTo: morePanel.centerXAnchor),
            joystickSpeedLabel.centerYAnchor.constraint(equalTo: joystickMinusButton.centerYAnchor),
            joystickPlusButton.trailingAnchor.constraint(equalTo: morePanel.trailingAnchor, constant: -8),
            joystickPlusButton.centerYAnchor.constraint(equalTo: joystickMinusButton.centerYAnchor),
            joystickPlusButton.widthAnchor.constraint(equalToConstant: 28),
            joystickPlusButton.heightAnchor.constraint(equalToConstant: 28)
        ])

        NSLayoutConstraint.activate([
            morePanel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            morePanel.bottomAnchor.constraint(equalTo: buttonStack.topAnchor, constant: -8),
            morePanel.widthAnchor.constraint(equalToConstant: 200),
            morePanel.heightAnchor.constraint(equalToConstant: 154)
        ])
    }

    private func updateScrollSpeedLabel() {
        scrollSpeedLabel.text = String(format: "滚轮速度 %.1f×", Double(0.1 + scrollSpeed * 1.4))
    }
    @objc private func scrollSpeedStep(_ sender: UIButton) {
        let delta: CGFloat = 0.1 / 1.4
        scrollSpeed = max(0, min(1, scrollSpeed + (sender.tag == 1 ? delta : -delta)))
        updateScrollSpeedLabel()
    }
    private func updateJoystickSpeedLabel() {
        joystickSpeedLabel.text = String(format: "摇杆速度 %.1f×", Double(0.5 + joystickSpeed * 1.5))
    }
    @objc private func joystickSpeedStep(_ sender: UIButton) {
        let delta: CGFloat = 0.1 / 1.5
        joystickSpeed = max(0, min(1, joystickSpeed + (sender.tag == 1 ? delta : -delta)))
        updateJoystickSpeedLabel()
    }

    // MARK: - 设备选择面板
    private func setupDevicePanel() {
        devicePanel = UIView()
        devicePanel.backgroundColor = UIColor(red: 0.02, green: 0.05, blue: 0.10, alpha: 0.97)
        devicePanel.layer.borderColor = theme.cgColor
        devicePanel.layer.borderWidth = 1.5
        devicePanel.layer.cornerRadius = 12
        devicePanel.isHidden = true
        devicePanel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(devicePanel)

        let title = UILabel()
        title.text = "选择要连接的设备"
        title.textColor = theme
        title.font = .systemFont(ofSize: 15, weight: .semibold)
        title.translatesAutoresizingMaskIntoConstraints = false
        devicePanel.addSubview(title)

        let close = UIButton(type: .system)
        close.setTitle("关闭", for: .normal)
        close.setTitleColor(theme, for: .normal)
        close.titleLabel?.font = .systemFont(ofSize: 13)
        close.translatesAutoresizingMaskIntoConstraints = false
        close.addTarget(self, action: #selector(closeDevicePanel), for: .touchUpInside)
        devicePanel.addSubview(close)

        let refresh = UIButton(type: .system)
        refresh.setTitle("重新扫描", for: .normal)
        refresh.setTitleColor(theme, for: .normal)
        refresh.titleLabel?.font = .systemFont(ofSize: 13)
        refresh.translatesAutoresizingMaskIntoConstraints = false
        refresh.addTarget(self, action: #selector(refreshDevices), for: .touchUpInside)
        devicePanel.addSubview(refresh)

        let allLabel = UILabel()
        allLabel.text = "显示全部 BLE 设备"
        allLabel.textColor = .lightGray
        allLabel.font = .systemFont(ofSize: 12)
        allLabel.translatesAutoresizingMaskIntoConstraints = false
        devicePanel.addSubview(allLabel)

        showAllSwitch = UISwitch()
        showAllSwitch.isOn = false
        showAllSwitch.onTintColor = theme
        showAllSwitch.translatesAutoresizingMaskIntoConstraints = false
        showAllSwitch.addTarget(self, action: #selector(showAllChanged), for: .valueChanged)
        devicePanel.addSubview(showAllSwitch)

        deviceTable = UITableView()
        deviceTable.backgroundColor = .clear
        deviceTable.separatorColor = theme.withAlphaComponent(0.25)
        deviceTable.dataSource = self
        deviceTable.delegate = self
        deviceTable.translatesAutoresizingMaskIntoConstraints = false
        devicePanel.addSubview(deviceTable)

        let empty = UILabel()
        empty.text = "尚未发现设备，点「重新扫描」"
        empty.textColor = .lightGray
        empty.font = .systemFont(ofSize: 12)
        empty.textAlignment = .center
        empty.tag = 999
        empty.translatesAutoresizingMaskIntoConstraints = false
        devicePanel.addSubview(empty)

        NSLayoutConstraint.activate([
            devicePanel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            devicePanel.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            devicePanel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            devicePanel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            title.topAnchor.constraint(equalTo: devicePanel.topAnchor, constant: 12),
            title.leadingAnchor.constraint(equalTo: devicePanel.leadingAnchor, constant: 14),
            close.topAnchor.constraint(equalTo: devicePanel.topAnchor, constant: 8),
            close.trailingAnchor.constraint(equalTo: devicePanel.trailingAnchor, constant: -14),
            refresh.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 10),
            refresh.leadingAnchor.constraint(equalTo: devicePanel.leadingAnchor, constant: 14),
            allLabel.centerYAnchor.constraint(equalTo: refresh.centerYAnchor),
            allLabel.leadingAnchor.constraint(equalTo: refresh.trailingAnchor, constant: 12),
            showAllSwitch.centerYAnchor.constraint(equalTo: refresh.centerYAnchor),
            showAllSwitch.leadingAnchor.constraint(equalTo: allLabel.trailingAnchor, constant: 8),
            deviceTable.topAnchor.constraint(equalTo: refresh.bottomAnchor, constant: 12),
            deviceTable.leadingAnchor.constraint(equalTo: devicePanel.leadingAnchor, constant: 8),
            deviceTable.trailingAnchor.constraint(equalTo: devicePanel.trailingAnchor, constant: -8),
            deviceTable.bottomAnchor.constraint(equalTo: devicePanel.bottomAnchor, constant: -10),
            empty.centerXAnchor.constraint(equalTo: deviceTable.centerXAnchor),
            empty.centerYAnchor.constraint(equalTo: deviceTable.centerYAnchor)
        ])
    }

    @objc private func openDevicePanel() {
        devicePanel.isHidden = false
        view.bringSubviewToFront(devicePanel)
        ble.rescan()
    }
    @objc private func closeDevicePanel() { devicePanel.isHidden = true }
    @objc private func refreshDevices() { ble.rescan() }
    @objc private func showAllChanged() {
        ble.filterByService = !showAllSwitch.isOn
        ble.rescan()
    }

    // MARK: - 按钮工厂
    private func makeStepButton(_ title: String) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.setTitleColor(theme, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        b.backgroundColor = theme.withAlphaComponent(0.08)
        b.layer.borderWidth = 1
        b.layer.borderColor = theme.cgColor
        b.layer.cornerRadius = 6
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }

    private func makeButton(icon: String, title: String, action: UInt8) -> UIButton {
        let b = UIButton(type: .system)
        b.backgroundColor = theme.withAlphaComponent(0.13)
        b.layer.borderWidth = 1.5
        b.layer.borderColor = theme.cgColor
        b.layer.cornerRadius = 11
        b.tintColor = theme
        let img = UIImageView(image: UIImage(systemName: symbol(for: icon)))
        img.tintColor = theme
        img.contentMode = .scaleAspectFit
        img.translatesAutoresizingMaskIntoConstraints = false
        img.isUserInteractionEnabled = false
        b.addSubview(img)
        let lbl = UILabel()
        lbl.text = title
        lbl.textColor = theme
        lbl.font = .systemFont(ofSize: 10)
        lbl.textAlignment = .center
        lbl.translatesAutoresizingMaskIntoConstraints = false
        lbl.isUserInteractionEnabled = false
        b.addSubview(lbl)
        NSLayoutConstraint.activate([
            img.centerXAnchor.constraint(equalTo: b.centerXAnchor),
            img.centerYAnchor.constraint(equalTo: b.centerYAnchor, constant: -6),
            img.widthAnchor.constraint(equalToConstant: 18),
            img.heightAnchor.constraint(equalToConstant: 18),
            lbl.centerXAnchor.constraint(equalTo: b.centerXAnchor),
            lbl.topAnchor.constraint(equalTo: img.bottomAnchor, constant: 2)
        ])
        b.tag = Int(action)
        b.addTarget(self, action: #selector(buttonTapped(_:)), for: .touchUpInside)
        return b
    }

    private func symbol(for icon: String) -> String {
        switch icon {
        case "↩": return "arrow.uturn.left"
        case "⌂": return "house"
        case "▤": return "square.stack"
        case "⋯": return "ellipsis"
        case "◎": return "hand.tap"
        default: return "circle"
        }
    }

    @objc private func buttonTapped(_ sender: UIButton) {
        if sender.tag == 255 { morePanel.isHidden.toggle(); return }
        if sender.tag == Int(TAP_BUTTON) { return }
        morePanel.isHidden = true
        ble.send(action: UInt8(sender.tag), x1: 0, y1: 0, x2: 0, y2: 0)
        flash(sender)
    }

    @objc private func moreTapped(_ sender: UIButton) {
        ble.send(action: UInt8(sender.tag), x1: 0, y1: 0, x2: 0, y2: 0)
    }

    private func flash(_ v: UIView) {
        let c = v.backgroundColor
        v.backgroundColor = theme
        UIView.animate(withDuration: 0.18) { v.backgroundColor = c }
    }

    // MARK: - 坐标发送
    private func sendCursorMove() {
        ble.send(action: ACT_MOVE, x1: lastCursor.x, y1: lastCursor.y,
                 x2: lastCursor.x, y2: lastCursor.y)
    }
    private func sendActionAtCursor(_ action: UInt8) {
        ble.send(action: action, x1: lastCursor.x, y1: lastCursor.y,
                 x2: lastCursor.x, y2: lastCursor.y)
    }
}

// MARK: - 设备列表
extension ViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        devicePanel.viewWithTag(999)?.isHidden = !deviceList.isEmpty
        return deviceList.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "dev")
            ?? UITableViewCell(style: .subtitle, reuseIdentifier: "dev")
        let d = deviceList[indexPath.row]
        cell.textLabel?.text = d.name + (d.hasTargetService ? "   ✓ FFE0" : "")
        cell.textLabel?.textColor = .white
        cell.textLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        cell.detailTextLabel?.text = "信号 \(d.rssi) dBm · \(d.peripheral.identifier.uuidString.prefix(8))"
        cell.detailTextLabel?.textColor = .lightGray
        cell.detailTextLabel?.font = .systemFont(ofSize: 11)
        cell.backgroundColor = .clear
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let d = deviceList[indexPath.row]
        devicePanel.isHidden = true
        ble.connect(to: d)
    }
}
