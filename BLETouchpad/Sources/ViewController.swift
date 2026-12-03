import UIKit

/// iPhone 端：远程触控板（盲操作）。固定横屏，左侧按钮列 + 右侧触控框。
/// v1.4：触控框只移动光标，不再触发点击/长按/滑动；点触统一由「点击」按钮完成。
class ViewController: UIViewController {

    // MARK: - 动作码（与安卓端一致）
    private let ACT_MOVE: UInt8       = 0
    private let ACT_CLICK: UInt8      = 1
    private let ACT_LONGPRESS: UInt8  = 2
    private let ACT_SWIPE: UInt8      = 3 // 协议保留，触控框不再发送
    private let ACT_BACK: UInt8       = 4
    private let ACT_HOME: UInt8       = 5
    private let ACT_RECENTS: UInt8    = 6
    private let ACT_SCREEN_OFF: UInt8 = 7
    private let ACT_SCREEN_ON: UInt8  = 8
    private let ACT_VOL_UP: UInt8     = 9
    private let ACT_VOL_DOWN: UInt8   = 10

    /// 「点击」按钮专用 tag，避免和系统动作码冲突
    private let TAP_BUTTON: UInt8 = 254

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
    private let scrollStrip = UIView()
    private let scrollTrack = UIView()
    private let scrollThumb = UIView()
    private let tapButton: UIButton = UIButton(type: .system)
    private let morePanel = UIView()
    private let padContainer = UIView()
    private let pad = UIView()
    private let padHint = UILabel()
    private let ratioTag = UILabel()
    private let cursorView = UIView()

    /// 目标屏幕宽高比
    private var padRatio: CGFloat = 16.0 / 9.0

    // MARK: - 设备选择面板
    private var devicePanel: UIView!
    private var deviceTable: UITableView!
    private var showAllSwitch: UISwitch!
    private var deviceList: [DiscoveredDevice] = []

    private let ble = BLEManager.shared

    // 光标状态：点击按钮使用最后一次光标位置
    private var lastCursor: (x: CGFloat, y: CGFloat) = (x: 0.5, y: 0.5)
    private var clickLongPressFired = false
    private var touchStart: CGPoint = .zero

    // 滚轮条状态
    private let scrollSpeedKey = "bletouchpad.scrollSpeed"
    private var scrollPanActive = false
    private var scrollTouchStarted = false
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

    // MARK: - 生命周期
    override func viewDidLoad() {
        super.viewDidLoad()
        print("[BLETouchpad] layout=LOGO_TAP_DRAG_V16")
        view.backgroundColor = bg
        setupUI()
        setupDevicePanel()
        bindBLE()
        ble.startScan()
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

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutPad()
    }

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
                self.padRatio = CGFloat(w) / CGFloat(h)
                self.ratioTag.text = String(format: "%d×%d", w, h)
                self.deviceLabel.text = String(format: "目标：%d×%d %@", w, h,
                                               orientation == 1 ? "横屏" : "竖屏")
                self.layoutPad()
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

    // MARK: - 搭建界面（固定横屏布局）
    private func setupUI() {
        // ---- 顶部：状态 / 目标 / 选择设备 ----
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

        // ---- 左侧按钮列 ----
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

        // ---- 「更多」右侧：上方滚轮条 + 下方点击按钮 ----
        setupScrollStrip()
        setupTapButton()

        // ---- 右侧触控框容器 ----
        padContainer.backgroundColor = .clear
        padContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(padContainer)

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

            padContainer.leadingAnchor.constraint(equalTo: tapButton.trailingAnchor, constant: 14),
            padContainer.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            padContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 62),
            padContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])

        // ---- 触控框：frame 手动布局 ----
        pad.layer.borderWidth = 3
        pad.layer.borderColor = theme.cgColor
        pad.layer.cornerRadius = 10
        pad.backgroundColor = theme.withAlphaComponent(0.08)
        pad.clipsToBounds = false
        padContainer.addSubview(pad)

        padHint.text = "框内移动光标 · 轻点点击 · 拖动滑动"
        padHint.textColor = .lightGray
        padHint.font = .systemFont(ofSize: 14)
        padHint.textAlignment = .center
        padHint.translatesAutoresizingMaskIntoConstraints = false
        pad.addSubview(padHint)

        ratioTag.text = "16:9"
        ratioTag.textColor = theme
        ratioTag.font = .systemFont(ofSize: 11, weight: .medium)
        ratioTag.backgroundColor = bg.withAlphaComponent(0.9)
        ratioTag.textAlignment = .center
        ratioTag.layer.cornerRadius = 4
        ratioTag.clipsToBounds = true
        ratioTag.translatesAutoresizingMaskIntoConstraints = false
        pad.addSubview(ratioTag)

        NSLayoutConstraint.activate([
            padHint.centerXAnchor.constraint(equalTo: pad.centerXAnchor),
            padHint.centerYAnchor.constraint(equalTo: pad.centerYAnchor),
            ratioTag.trailingAnchor.constraint(equalTo: pad.trailingAnchor, constant: -10),
            ratioTag.bottomAnchor.constraint(equalTo: pad.bottomAnchor, constant: -10)
        ])

        cursorView.frame = CGRect(x: 0, y: 0, width: 26, height: 26)
        cursorView.layer.cornerRadius = 13
        cursorView.layer.borderWidth = 2
        cursorView.layer.borderColor = theme.cgColor
        cursorView.backgroundColor = theme.withAlphaComponent(0.18)
        cursorView.isUserInteractionEnabled = false
        cursorView.alpha = 0
        pad.addSubview(cursorView)

        // ---- 更多面板 ----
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

        // 音量行：−  音量  +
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

        // 滚轮速度行：−  滚轮速度 1.0×  +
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
            morePanel.heightAnchor.constraint(equalToConstant: 168)
        ])
    }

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

    private func setupTapButton() {
        let b = makeButton(icon: "◎", title: "点击", action: TAP_BUTTON)
        b.tag = Int(TAP_BUTTON)
        b.translatesAutoresizingMaskIntoConstraints = false

        let longPress = UILongPressGestureRecognizer(target: self,
                                                      action: #selector(clickButtonLongPressed(_:)))
        longPress.minimumPressDuration = 0.55
        longPress.cancelsTouchesInView = true
        b.addGestureRecognizer(longPress)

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

    // MARK: - 触控框按目标比例居中
    private func layoutPad() {
        let box = padContainer.bounds
        guard box.width > 2, box.height > 2 else { return }
        let r = max(0.25, min(4.0, padRatio))
        var w = box.width
        var h = w / r
        if h > box.height {
            h = box.height
            w = h * r
        }
        pad.frame = CGRect(x: (box.width - w) / 2,
                           y: (box.height - h) / 2,
                           width: w, height: h)
    }

    // MARK: - 按钮动作
    @objc private func buttonTapped(_ sender: UIButton) {
        if sender.tag == 255 {
            morePanel.isHidden.toggle()
            return
        }

        morePanel.isHidden = true

        if sender.tag == Int(TAP_BUTTON) {
            if clickLongPressFired {
                clickLongPressFired = false
                return
            }
            sendActionAtCursor(ACT_CLICK)
            flash(sender)
            return
        }

        ble.send(action: UInt8(sender.tag), x1: 0, y1: 0, x2: 0, y2: 0)
        flash(sender)
    }

    @objc private func clickButtonLongPressed(_ gr: UILongPressGestureRecognizer) {
        switch gr.state {
        case .began:
            clickLongPressFired = true
            sendActionAtCursor(ACT_LONGPRESS)
            flash(tapButton)
        case .ended, .cancelled, .failed:
            NSObject.cancelPreviousPerformRequests(withTarget: self,
                                                   selector: #selector(resetClickLongPressFlag),
                                                   object: nil)
            perform(#selector(resetClickLongPressFlag), with: nil, afterDelay: 0.12)
        default:
            break
        }
    }

    @objc private func resetClickLongPressFlag() {
        clickLongPressFired = false
    }

    private func updateScrollSpeedLabel() {
        scrollSpeedLabel.text = String(format: "滚轮速度 %.1f×", Double(0.5 + scrollSpeed))
    }

    @objc private func scrollSpeedStep(_ sender: UIButton) {
        let delta: CGFloat = sender.tag == 1 ? 0.1 : -0.1
        scrollSpeed = max(0, min(1, scrollSpeed + delta))
        updateScrollSpeedLabel()
    }

    // MARK: - 滚轮条：上下滑动 = 目标页上下滑动
    @objc private func scrollStripPanned(_ gr: UIPanGestureRecognizer) {
        switch gr.state {
        case .began:
            scrollPanActive = true
            lastScrollY = 0
            scrollAccum = 0

        case .changed:
            let t = gr.translation(in: scrollStrip)
            let delta = t.y - lastScrollY
            lastScrollY = t.y
            scrollAccum += delta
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
        // 哪里是光标，就在哪里滚：x 固定取当前光标 x，y 围绕当前光标上下取一段
        let x = lastCursor.x
        let span = scrollSpan
        let upper = min(0.94, lastCursor.y + span)
        let lower = max(0.06, lastCursor.y - span)
        let y1 = up ? upper : lower
        let y2 = up ? lower : upper
        ble.send(action: ACT_SWIPE, x1: x, y1: y1, x2: x, y2: y2)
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

    // MARK: - 触控框：移动光标 + 点击 + 拖动（无长按）
    private func pointInPad(_ p: CGPoint) -> CGPoint? {
        let r = pad.convert(pad.bounds, to: view)
        return r.contains(p) ? p : nil
    }

    private func pointInScrollStrip(_ p: CGPoint) -> Bool {
        let r = scrollStrip.convert(scrollStrip.bounds, to: view)
        return r.contains(p)
    }

    /// 屏幕坐标 → 目标屏幕归一化坐标
    private func normalize(_ p: CGPoint) -> (CGFloat, CGFloat) {
        let r = pad.convert(pad.bounds, to: view)
        let nx = (p.x - r.minX) / r.width
        let ny = (p.y - r.minY) / r.height
        return (max(0, min(1, nx)), max(0, min(1, ny)))
    }

    private func moveCursor(to p: CGPoint) {
        cursorView.alpha = 1
        let local = pad.convert(p, from: view)
        cursorView.center = local
        lastCursor = normalize(p)
    }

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

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let p = touches.first?.location(in: view) else { return }
        if scrollTouchStarted || scrollPanActive || pointInScrollStrip(p) {
            scrollTouchStarted = true
            return
        }
        guard pointInPad(p) != nil else { return }
        touchStart = p
        moveCursor(to: p)
        sendCursorMove()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let p = touches.first?.location(in: view) else { return }
        if scrollTouchStarted || scrollPanActive { return }
        guard pointInPad(p) != nil else { return }
        moveCursor(to: p)
        sendCursorMove()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let p = touches.first?.location(in: view) else { return }
        if scrollTouchStarted || scrollPanActive {
            scrollTouchStarted = false
            scrollPanActive = false
            return
        }
        if pointInPad(p) != nil {
            moveCursor(to: p)
        }

        let dist = hypot(p.x - touchStart.x, p.y - touchStart.y)
        if dist < 12 {
            // 轻点：在当前光标位置点击
            sendActionAtCursor(ACT_CLICK)
        } else {
            // 拖动：从起点到终点滑动；不触发长按
            let (sx, sy) = normalize(touchStart)
            let (ex, ey) = normalize(p)
            ble.send(action: ACT_SWIPE, x1: sx, y1: sy, x2: ex, y2: ey)
        }
        sendCursorMove()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        if scrollTouchStarted || scrollPanActive {
            scrollTouchStarted = false
            scrollPanActive = false
            return
        }
        sendCursorMove()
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
