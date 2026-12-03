import UIKit
import QuartzCore

/// iPhone 端：固定摇杆版（跟手 + 速度可调）。摇杆只移动目标端圆点，摇杆本身不点击。
/// 摇杆头实时跟随手指在底盘内的位置；按住「点击」+ 推摇杆 = 拖动；「点击」单独长按 5 秒 = 长按。
/// 摇杆大小/位置放大右移；摇杆速度在「更多」面板用 − 标签 + 调节。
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
    private let buttonStack = UIStackView()
    private let scrollSpeedLabel = UILabel()
    private var volumeMinusButton: UIButton!
    private var volumePlusButton: UIButton!
    private var speedMinusButton: UIButton!
    private var speedPlusButton: UIButton!
    private let joystickSpeedLabel = UILabel()
    private var joystickMinusButton: UIButton!
    private var joystickPlusButton: UIButton!
    private let scrollStrip = UIView()
    private let scrollTrack = UIView()
    private let scrollThumb = UIView()
    private let tapButton: UIButton = UIButton(type: .system)
    private var tapInnerButton: UIButton!
    private let morePanel = UIView()
    private let joystickContainer = UIView()
    private let joystickBase = UIView()
    private let joystickRing = UIView()
    private let joystickKnob = UIView()
    private let joystickHint = UILabel()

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

    // MARK: - 滚轮条状态
    private let scrollSpeedKey = "bletouchpad.scrollSpeed"
    private var scrollPanActive = false
    private var scrollAccum: CGFloat = 0
    private var lastScrollY: CGFloat = 0
    private var lastScrollSendTime: TimeInterval = 0

    private var scrollSpeed: CGFloat {
        get {
            let v = UserDefaults.standard.object(forKey: scrollSpeedKey) as? Float ?? 0.5
            return max(0, min(1, CGFloat(v)))
        }
        set {
            UserDefaults.standard.set(Float(newValue), forKey: scrollSpeedKey)
        }
    }

    private var scrollSpan: CGFloat { 0.16 + scrollSpeed * 0.44 }
    private var scrollThreshold: CGFloat { 48 - scrollSpeed * 24 }
    private var scrollInterval: TimeInterval { 0.42 - scrollSpeed * 0.20 }

    // MARK: - 摇杆速度状态（默认 1.0×）
    private let joystickSpeedKey = "bletouchpad.joystickSpeed"
    private var joystickSpeed: CGFloat {
        get {
            let v = UserDefaults.standard.object(forKey: joystickSpeedKey) as? Float ?? 0.5
            return max(0, min(1, CGFloat(v)))
        }
        set {
            UserDefaults.standard.set(Float(newValue), forKey: joystickSpeedKey)
        }
    }
    // 摇杆光标移动速度倍率：0.5×~1.5×
    private var joystickMoveSpeed: CGFloat { 0.55 * (0.5 + joystickSpeed) }

    // MARK: - 生命周期
    override func viewDidLoad() {
        super.viewDidLoad()
        print("[BLETouchpad] layout=JOYSTICK_FOLLOW_V18")
        view.backgroundColor = bg
        setupUI()
        setupDevicePanel()
        bindBLE()
        ble.startScan()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        invalidateJoystickLoop()
    }

    deinit {
        invalidateJoystickLoop()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if #available(iOS 16.0, *) {
            setNeedsUpdateOfSupportedInterfaceOrientations()
            if let scene = view.window?.windowScene {
                scene.requestGeometryUpdate(.iOS(interfaceOrientations: .landscape))
            }
        }
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }
    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation { .landscapeRight }
    override var shouldAutorotate: Bool { true }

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

    // MARK: - 搭建界面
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

        buttonStack.axis = .vertical
        buttonStack.distribution = .fillEqually
        buttonStack.spacing = 10
        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(buttonStack)

        let items: [(String, String, UInt8)] = [
            ("↩", "返回", ACT_BACK),
            ("⌂", "主页", ACT_HOME),
            ("▤", "多任务", ACT_RECENTS),
            ("⋯", "更多", 255)
        ]
        for (icon, title, action) in items {
            buttonStack.addArrangedSubview(makeButton(icon: icon, title: title, action: action))
        }

        setupScrollStrip()
        setupTapButton()

        joystickContainer.backgroundColor = .clear
        joystickContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(joystickContainer)

        NSLayoutConstraint.activate([
            buttonStack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            buttonStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 62),
            buttonStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            buttonStack.widthAnchor.constraint(equalToConstant: 62),

            scrollStrip.leadingAnchor.constraint(equalTo: buttonStack.trailingAnchor, constant: 8),
            scrollStrip.trailingAnchor.constraint(equalTo: buttonStack.trailingAnchor, constant: 70),
            scrollStrip.topAnchor.constraint(equalTo: buttonStack.topAnchor),
            scrollStrip.heightAnchor.constraint(equalTo: buttonStack.arrangedSubviews[0].heightAnchor,
                                               multiplier: 3, constant: 20),

            tapButton.leadingAnchor.constraint(equalTo: scrollStrip.leadingAnchor),
            tapButton.trailingAnchor.constraint(equalTo: scrollStrip.trailingAnchor),
            tapButton.topAnchor.constraint(equalTo: scrollStrip.bottomAnchor, constant: 10),
            tapButton.bottomAnchor.constraint(equalTo: buttonStack.bottomAnchor),

            joystickContainer.leadingAnchor.constraint(equalTo: tapButton.trailingAnchor, constant: 22),
            joystickContainer.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -14),
            joystickContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 62),
            joystickContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])

        setupJoystick()
        setupMorePanel()
    }

    // MARK: - 固定摇杆
    private func setupJoystick() {
        joystickBase.backgroundColor = UIColor(red: 0.04, green: 0.10, blue: 0.18, alpha: 1.0)
        joystickBase.layer.borderWidth = 2.5
        joystickBase.layer.borderColor = theme.cgColor
        joystickBase.layer.cornerRadius = 110
        joystickBase.isUserInteractionEnabled = true
        joystickBase.translatesAutoresizingMaskIntoConstraints = false
        joystickContainer.addSubview(joystickBase)

        joystickRing.backgroundColor = .clear
        joystickRing.layer.borderWidth = 2
        joystickRing.layer.borderColor = UIColor(red: 0.11, green: 0.24, blue: 0.36, alpha: 1.0).cgColor
        joystickRing.layer.cornerRadius = 70
        joystickRing.isUserInteractionEnabled = false
        joystickRing.translatesAutoresizingMaskIntoConstraints = false
        joystickBase.addSubview(joystickRing)

        joystickKnob.backgroundColor = theme
        joystickKnob.layer.borderWidth = 2
        joystickKnob.layer.borderColor = bg.cgColor
        joystickKnob.layer.cornerRadius = 28
        joystickKnob.isUserInteractionEnabled = false
        joystickKnob.translatesAutoresizingMaskIntoConstraints = false
        joystickBase.addSubview(joystickKnob)

        joystickHint.text = "摇杆 · 松开复位"
        joystickHint.textColor = .lightGray
        joystickHint.font = .systemFont(ofSize: 11)
        joystickHint.textAlignment = .center
        joystickHint.translatesAutoresizingMaskIntoConstraints = false
        joystickContainer.addSubview(joystickHint)

        NSLayoutConstraint.activate([
            joystickBase.centerXAnchor.constraint(equalTo: joystickContainer.centerXAnchor),
            joystickBase.centerYAnchor.constraint(equalTo: joystickContainer.centerYAnchor, constant: -16),
            joystickBase.widthAnchor.constraint(equalToConstant: 220),
            joystickBase.heightAnchor.constraint(equalToConstant: 220),

            joystickRing.centerXAnchor.constraint(equalTo: joystickBase.centerXAnchor),
            joystickRing.centerYAnchor.constraint(equalTo: joystickBase.centerYAnchor),
            joystickRing.widthAnchor.constraint(equalToConstant: 140),
            joystickRing.heightAnchor.constraint(equalToConstant: 140),

            joystickKnob.centerXAnchor.constraint(equalTo: joystickBase.centerXAnchor),
            joystickKnob.centerYAnchor.constraint(equalTo: joystickBase.centerYAnchor),
            joystickKnob.widthAnchor.constraint(equalToConstant: 56),
            joystickKnob.heightAnchor.constraint(equalToConstant: 56),

            joystickHint.centerXAnchor.constraint(equalTo: joystickContainer.centerXAnchor),
            joystickHint.bottomAnchor.constraint(equalTo: joystickContainer.bottomAnchor, constant: -8)
        ])

        let pan = UIPanGestureRecognizer(target: self, action: #selector(joystickPanned(_:)))
        pan.minimumNumberOfTouches = 1
        pan.maximumNumberOfTouches = 1
        joystickBase.addGestureRecognizer(pan)
    }

    @objc private func joystickPanned(_ gr: UIPanGestureRecognizer) {
        // 摇杆头跟随手指在底盘内的绝对位置，而不是从按下点算起的位移，
        // 这样按下瞬间不会跳变，推起来"跟手"。
        func updateKnob(with gr: UIPanGestureRecognizer) {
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
                longPressTimer?.invalidate()
            }
            updateKnob(with: gr)
            startJoystickLoop()

        case .changed:
            updateKnob(with: gr)

        case .ended, .cancelled, .failed:
            joystickPanActive = false
            joystickValue = .zero
            UIView.animate(withDuration: 0.18) {
                self.joystickKnob.transform = .identity
            }
            displayLink?.isPaused = true

        @unknown default:
            break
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
        guard joystickPanActive else {
            link.isPaused = true
            return
        }
        let dt = min(0.05, link.timestamp - lastTickTime)
        lastTickTime = link.timestamp

        guard abs(joystickValue.x) > 0.02 || abs(joystickValue.y) > 0.02 else { return }

        let prev = lastCursor
        let speed = joystickMoveSpeed
        lastCursor.x = max(0, min(1, lastCursor.x + joystickValue.x * speed * CGFloat(dt)))
        lastCursor.y = max(0, min(1, lastCursor.y - joystickValue.y * speed * CGFloat(dt)))

        if dragUsedWhileHeld {
            let now = Date().timeIntervalSince1970
            let moved = hypot(lastCursor.x - prev.x, lastCursor.y - prev.y)
            if moved > 0.004 && now - lastDragSendTime > 0.08 {
                ble.send(action: ACT_SWIPE,
                         x1: prev.x, y1: prev.y,
                         x2: lastCursor.x, y2: lastCursor.y)
                lastDragSendTime = now
            }
        } else {
            sendCursorMove()
        }
    }

    // MARK: - 滚轮条
    private func setupScrollStrip() {
        scrollStrip.backgroundColor = UIColor(red: 0.05, green: 0.13, blue: 0.22, alpha: 1.0)
        scrollStrip.layer.borderWidth = 2
        scrollStrip.layer.borderColor = theme.cgColor
        scrollStrip.layer.cornerRadius = 14
        scrollStrip.clipsToBounds = true
        scrollStrip.isUserInteractionEnabled = true
        scrollStrip.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollStrip)

        scrollTrack.backgroundColor = UIColor(red: 0.11, green: 0.24, blue: 0.36, alpha: 1.0)
        scrollTrack.layer.cornerRadius = 6
        scrollTrack.translatesAutoresizingMaskIntoConstraints = false
        scrollStrip.addSubview(scrollTrack)

        scrollThumb.backgroundColor = theme
        scrollThumb.layer.cornerRadius = 10
        scrollThumb.translatesAutoresizingMaskIntoConstraints = false
        scrollStrip.addSubview(scrollThumb)

        let label = UILabel()
        label.text = "滚轮"
        label.textColor = theme
        label.font = .systemFont(ofSize: 11, weight: .medium)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        scrollStrip.addSubview(label)

        NSLayoutConstraint.activate([
            scrollTrack.centerXAnchor.constraint(equalTo: scrollStrip.centerXAnchor),
            scrollTrack.topAnchor.constraint(equalTo: scrollStrip.topAnchor, constant: 18),
            scrollTrack.bottomAnchor.constraint(equalTo: scrollStrip.bottomAnchor, constant: -30),
            scrollTrack.widthAnchor.constraint(equalToConstant: 12),
            scrollThumb.centerXAnchor.constraint(equalTo: scrollStrip.centerXAnchor),
            scrollThumb.centerYAnchor.constraint(equalTo: scrollStrip.centerYAnchor, constant: -6),
            scrollThumb.widthAnchor.constraint(equalToConstant: 20),
            scrollThumb.heightAnchor.constraint(equalToConstant: 38),
            label.leadingAnchor.constraint(equalTo: scrollStrip.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: scrollStrip.trailingAnchor),
            label.bottomAnchor.constraint(equalTo: scrollStrip.bottomAnchor, constant: -6)
        ])

        let pan = UIPanGestureRecognizer(target: self, action: #selector(scrollStripPanned(_:)))
        pan.minimumNumberOfTouches = 1
        pan.maximumNumberOfTouches = 1
        scrollStrip.addGestureRecognizer(pan)
    }

    @objc private func scrollStripPanned(_ gr: UIPanGestureRecognizer) {
        switch gr.state {
        case .began:
            scrollPanActive = true
            lastScrollY = 0
            scrollAccum = 0

        case .changed:
            let t = gr.translation(in: scrollStrip)
            scrollAccum += t.y - lastScrollY
            lastScrollY = t.y
            scrollThumb.transform = CGAffineTransform(translationX: 0,
                                                      y: max(-30, min(30, t.y)))
            let now = Date().timeIntervalSince1970
            if abs(scrollAccum) >= scrollThreshold && now - lastScrollSendTime > scrollInterval {
                sendScrollSwipe(up: scrollAccum < 0)
                scrollAccum = 0
                lastScrollSendTime = now
            }

        case .ended, .cancelled, .failed:
            let now = Date().timeIntervalSince1970
            if abs(scrollAccum) >= scrollThreshold * 0.5 && now - lastScrollSendTime > 0.15 {
                sendScrollSwipe(up: scrollAccum < 0)
                lastScrollSendTime = now
            }
            scrollPanActive = false
            scrollAccum = 0
            lastScrollY = 0
            UIView.animate(withDuration: 0.18) {
                self.scrollThumb.transform = .identity
            }

        @unknown default:
            break
        }
    }

    private func sendScrollSwipe(up: Bool) {
        let x = lastCursor.x
        let span = scrollSpan
        let upper = min(0.94, lastCursor.y + span)
        let lower = max(0.06, lastCursor.y - span)
        let y1 = up ? upper : lower
        let y2 = up ? lower : upper
        ble.send(action: ACT_SWIPE, x1: x, y1: y1, x2: x, y2: y2)
    }

    // MARK: - 点击按钮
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
        NSLayoutConstraint.activate([
            b.leadingAnchor.constraint(equalTo: tapButton.leadingAnchor),
            b.trailingAnchor.constraint(equalTo: tapButton.trailingAnchor),
            b.topAnchor.constraint(equalTo: tapButton.topAnchor),
            b.bottomAnchor.constraint(equalTo: tapButton.bottomAnchor)
        ])
        view.addSubview(tapButton)
    }

    @objc private func clickButtonDown() {
        clickButtonHeld = true
        longPressFired = false
        dragUsedWhileHeld = false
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
        clickButtonHeld = false
        longPressFired = false
        dragUsedWhileHeld = false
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

        let moreItems: [(String, UInt8)] = [
            ("◐ 熄屏", ACT_SCREEN_OFF), ("☀ 亮屏", ACT_SCREEN_ON)
        ]
        var prev: UIView? = nil
        for (title, action) in moreItems {
            let b = UIButton(type: .system)
            b.setTitle(title, for: .normal)
            b.setTitleColor(theme, for: .normal)
            b.titleLabel?.font = .systemFont(ofSize: 13)
            b.contentHorizontalAlignment = .left
            b.tag = Int(action)
            b.addTarget(self, action: #selector(moreTapped(_:)), for: .touchUpInside)
            b.translatesAutoresizingMaskIntoConstraints = false
            morePanel.addSubview(b)
            NSLayoutConstraint.activate([
                b.leadingAnchor.constraint(equalTo: morePanel.leadingAnchor, constant: 8),
                b.trailingAnchor.constraint(equalTo: morePanel.trailingAnchor, constant: -8),
                b.heightAnchor.constraint(equalToConstant: 34),
                b.topAnchor.constraint(equalTo: prev?.bottomAnchor ?? morePanel.topAnchor,
                                       constant: prev == nil ? 6 : 2)
            ])
            prev = b
        }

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
            volumeMinusButton.topAnchor.constraint(equalTo: prev?.bottomAnchor ?? morePanel.topAnchor, constant: 10),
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
            speedMinusButton.topAnchor.constraint(equalTo: prev?.bottomAnchor ?? morePanel.topAnchor, constant: 10),
            speedMinusButton.widthAnchor.constraint(equalToConstant: 28),
            speedMinusButton.heightAnchor.constraint(equalToConstant: 28),
            scrollSpeedLabel.centerXAnchor.constraint(equalTo: morePanel.centerXAnchor),
            scrollSpeedLabel.centerYAnchor.constraint(equalTo: speedMinusButton.centerYAnchor),
            speedPlusButton.trailingAnchor.constraint(equalTo: morePanel.trailingAnchor, constant: -8),
            speedPlusButton.centerYAnchor.constraint(equalTo: speedMinusButton.centerYAnchor),
            speedPlusButton.widthAnchor.constraint(equalToConstant: 28),
            speedPlusButton.heightAnchor.constraint(equalToConstant: 28),
            morePanel.leadingAnchor.constraint(equalTo: tapButton.trailingAnchor, constant: 8),
            morePanel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            morePanel.widthAnchor.constraint(equalToConstant: 176),
            morePanel.heightAnchor.constraint(equalToConstant: 206)
        ])
        prev = speedMinusButton

        // 摇杆速度：与音量/滚轮速度同款 − 标签 + 样式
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
            joystickMinusButton.topAnchor.constraint(equalTo: prev!.bottomAnchor, constant: 10),
            joystickMinusButton.widthAnchor.constraint(equalToConstant: 28),
            joystickMinusButton.heightAnchor.constraint(equalToConstant: 28),
            joystickSpeedLabel.centerXAnchor.constraint(equalTo: morePanel.centerXAnchor),
            joystickSpeedLabel.centerYAnchor.constraint(equalTo: joystickMinusButton.centerYAnchor),
            joystickPlusButton.trailingAnchor.constraint(equalTo: morePanel.trailingAnchor, constant: -8),
            joystickPlusButton.centerYAnchor.constraint(equalTo: joystickMinusButton.centerYAnchor),
            joystickPlusButton.widthAnchor.constraint(equalToConstant: 28),
            joystickPlusButton.heightAnchor.constraint(equalToConstant: 28)
        ])
    }

    private func updateScrollSpeedLabel() {
        scrollSpeedLabel.text = String(format: "滚轮速度 %.1f×", Double(0.5 + scrollSpeed))
    }

    @objc private func scrollSpeedStep(_ sender: UIButton) {
        let delta: CGFloat = sender.tag == 1 ? 0.1 : -0.1
        scrollSpeed = max(0, min(1, scrollSpeed + delta))
        updateScrollSpeedLabel()
    }

    private func updateJoystickSpeedLabel() {
        joystickSpeedLabel.text = String(format: "摇杆速度 %.1f×", Double(0.5 + joystickSpeed))
    }

    @objc private func joystickSpeedStep(_ sender: UIButton) {
        let delta: CGFloat = sender.tag == 1 ? 0.1 : -0.1
        joystickSpeed = max(0, min(1, joystickSpeed + delta))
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
            devicePanel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 40),
            devicePanel.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -40),
            devicePanel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            devicePanel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            title.topAnchor.constraint(equalTo: devicePanel.topAnchor, constant: 12),
            title.leadingAnchor.constraint(equalTo: devicePanel.leadingAnchor, constant: 14),
            close.topAnchor.constraint(equalTo: devicePanel.topAnchor, constant: 8),
            close.trailingAnchor.constraint(equalTo: devicePanel.trailingAnchor, constant: -14),
            refresh.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 10),
            refresh.leadingAnchor.constraint(equalTo: devicePanel.leadingAnchor, constant: 14),
            allLabel.centerYAnchor.constraint(equalTo: refresh.centerYAnchor),
            allLabel.leadingAnchor.constraint(equalTo: refresh.trailingAnchor, constant: 16),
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

    @objc private func closeDevicePanel() {
        devicePanel.isHidden = true
    }

    @objc private func refreshDevices() {
        ble.rescan()
    }

    @objc private func showAllChanged() {
        ble.filterByService = !showAllSwitch.isOn
        ble.rescan()
    }

    // MARK: - 按钮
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
            img.centerYAnchor.constraint(equalTo: b.centerYAnchor, constant: -7),
            img.widthAnchor.constraint(equalToConstant: 20),
            img.heightAnchor.constraint(equalToConstant: 20),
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
        if sender.tag == 255 {
            morePanel.isHidden.toggle()
            return
        }
        if sender.tag == Int(TAP_BUTTON) { return }
        morePanel.isHidden = true
        ble.send(action: UInt8(sender.tag), x1: 0, y1: 0, x2: 0, y2: 0)
        flash(sender)
    }

    @objc private func moreTapped(_ sender: UIButton) {
        // 面板保持打开，方便连续点音量 +/-
        ble.send(action: UInt8(sender.tag), x1: 0, y1: 0, x2: 0, y2: 0)
    }

    private func flash(_ v: UIView) {
        let c = v.backgroundColor
        v.backgroundColor = theme
        UIView.animate(withDuration: 0.18) { v.backgroundColor = c }
    }

    // MARK: - 坐标发送
    private func sendCursorMove() {
        ble.send(action: ACT_MOVE,
                 x1: lastCursor.x, y1: lastCursor.y,
                 x2: lastCursor.x, y2: lastCursor.y)
    }

    private func sendActionAtCursor(_ action: UInt8) {
        ble.send(action: action,
                 x1: lastCursor.x, y1: lastCursor.y,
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
