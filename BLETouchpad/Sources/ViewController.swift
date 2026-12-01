import UIKit

/// iPhone 端：远程触控板（盲操作）。
/// - 触控框按目标设备宽高比自动绘制，框内触摸才生效
/// - 目标横屏：按钮竖排在左、触控框在右；目标竖屏：触控框在上、按钮横排在下
/// - 收到安卓上报的方向/分辨率后自动切换布局
class ViewController: UIViewController {

    // MARK: - 动作码（与安卓端一致）
    private let ACT_MOVE: UInt8      = 0
    private let ACT_CLICK: UInt8     = 1
    private let ACT_LONGPRESS: UInt8 = 2
    private let ACT_SWIPE: UInt8     = 3
    private let ACT_BACK: UInt8      = 4
    private let ACT_HOME: UInt8      = 5
    private let ACT_RECENTS: UInt8   = 6
    private let ACT_SCREEN_OFF: UInt8 = 7   // 熄屏
    private let ACT_SCREEN_ON: UInt8  = 8   // 亮屏
    private let ACT_VOL_UP: UInt8     = 9   // 音量+
    private let ACT_VOL_DOWN: UInt8   = 10  // 音量-

    // 主题蓝
    private let theme = UIColor(red: 0.31, green: 0.69, blue: 1.0, alpha: 1.0) // #4FB0FF
    private let bg = UIColor(red: 0.03, green: 0.06, blue: 0.12, alpha: 1.0)   // #08101F

    // MARK: - UI
    private let statusLabel = UILabel()
    private let deviceLabel = UILabel()
    private let padContainer = UIView()   // 触控框占位（负责按比例布局）
    private let pad = UIView()            // 实际触控框（蓝色边框）
    private let padHint = UILabel()
    private let ratioTag = UILabel()
    private let cursorView = UIView()
    private let buttonStack = UIStackView()  // 左竖排 / 下横排
    private var morePanel: UIView!
    private var padRatio: CGFloat = 16.0 / 9.0
    private var isLandscapeTarget = true

    private let ble = BLEManager.shared

    // 手势状态
    private var touchStart: CGPoint = .zero
    private var touchStartTime: TimeInterval = 0
    private var longPressFired = false
    private var longPressTimer: Timer?

    // MARK: - 设备选择
    private var deviceButton: UIButton!
    private var devicePanel: UIView!
    private var deviceTable: UITableView!
    private var showAllSwitch: UISwitch!
    private var deviceList: [DiscoveredDevice] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = bg
        setupUI()
        bindBLE()
        ble.startScan()
    }

    // MARK: - BLE 回调绑定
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
                self.isLandscapeTarget = (orientation == 1)
                self.padRatio = CGFloat(w) / CGFloat(h)
                self.ratioTag.text = String(format: "%d:%d", w, h)
                self.deviceLabel.text = String(format: "目标：%d×%d %@", w, h,
                                               orientation == 1 ? "横屏" : "竖屏")
                self.applyLayout()
            }
        }
    }

    // MARK: - 搭建界面
    private func setupUI() {
        // 右上角「选择设备」按钮
        deviceButton = UIButton(type: .system)
        deviceButton.setTitle("选择设备", for: .normal)
        deviceButton.setTitleColor(theme, for: .normal)
        deviceButton.titleLabel?.font = .systemFont(ofSize: 12, weight: .medium)
        deviceButton.layer.borderWidth = 1
        deviceButton.layer.borderColor = theme.cgColor
        deviceButton.layer.cornerRadius = 6
        deviceButton.translatesAutoresizingMaskIntoConstraints = false
        deviceButton.addTarget(self, action: #selector(openDevicePanel), for: .touchUpInside)
        view.addSubview(deviceButton)
        NSLayoutConstraint.activate([
            deviceButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 6),
            deviceButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
            deviceButton.widthAnchor.constraint(equalToConstant: 76),
            deviceButton.heightAnchor.constraint(equalToConstant: 28)
        ])

        // 顶部状态/设备
        statusLabel.text = "● 初始化…"
        statusLabel.textColor = theme
        statusLabel.font = .systemFont(ofSize: 12, weight: .medium)
        statusLabel.numberOfLines = 2
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusLabel)

        deviceLabel.text = "目标：未连接"
        deviceLabel.textColor = .lightGray
        deviceLabel.font = .systemFont(ofSize: 12)
        deviceLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(deviceLabel)

        NSLayoutConstraint.activate([
            statusLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            statusLabel.trailingAnchor.constraint(equalTo: deviceButton.leadingAnchor, constant: -8),
            deviceLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 4),
            deviceLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            deviceLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])

        // 触控框容器
        padContainer.backgroundColor = .clear
        padContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(padContainer)

        // 触控框：蓝粗边 + 淡蓝填充 + 四角标记
        pad.layer.borderWidth = 3
        pad.layer.borderColor = theme.cgColor
        pad.layer.cornerRadius = 8
        pad.backgroundColor = theme.withAlphaComponent(0.08)
        pad.clipsToBounds = false
        pad.translatesAutoresizingMaskIntoConstraints = false
        padContainer.addSubview(pad)
        addCornerMarks(to: pad)

        padHint.text = "在框内点触 / 滑动"
        padHint.textColor = .lightGray
        padHint.font = .systemFont(ofSize: 12)
        padHint.textAlignment = .center
        padHint.translatesAutoresizingMaskIntoConstraints = false
        pad.addSubview(padHint)

        ratioTag.text = "16:9"
        ratioTag.textColor = theme
        ratioTag.font = .systemFont(ofSize: 10, weight: .medium)
        ratioTag.backgroundColor = bg.withAlphaComponent(0.85)
        ratioTag.textAlignment = .center
        ratioTag.layer.cornerRadius = 4
        ratioTag.translatesAutoresizingMaskIntoConstraints = false
        pad.addSubview(ratioTag)

        NSLayoutConstraint.activate([
            padHint.centerXAnchor.constraint(equalTo: pad.centerXAnchor),
            padHint.centerYAnchor.constraint(equalTo: pad.centerYAnchor),
            ratioTag.trailingAnchor.constraint(equalTo: pad.trailingAnchor, constant: -6),
            ratioTag.bottomAnchor.constraint(equalTo: pad.bottomAnchor, constant: -5),
            ratioTag.widthAnchor.constraint(equalToConstant: 46),
            ratioTag.heightAnchor.constraint(equalToConstant: 18)
        ])

        // 虚拟指针（圆圈）
        cursorView.frame = CGRect(x: 0, y: 0, width: 26, height: 26)
        cursorView.layer.cornerRadius = 13
        cursorView.layer.borderWidth = 2
        cursorView.layer.borderColor = theme.cgColor
        cursorView.backgroundColor = theme.withAlphaComponent(0.18)
        cursorView.isUserInteractionEnabled = false
        cursorView.alpha = 0
        pad.addSubview(cursorView)

        // 按钮栏
        buttonStack.axis = .vertical
        buttonStack.distribution = .fillEqually
        buttonStack.spacing = 9
        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(buttonStack)

        let items: [(String, String, UInt8)] = [
            ("↩", "返回", ACT_BACK),
            ("⌂", "主页", ACT_HOME),
            ("▤", "多任务", ACT_RECENTS),
            ("⋯", "更多", 255)  // 255 = 弹出更多面板
        ]
        for (icon, title, action) in items {
            let b = makeButton(icon: icon, title: title, action: action)
            buttonStack.addArrangedSubview(b)
        }

        // 更多面板
        morePanel = UIView()
        morePanel.backgroundColor = UIColor(red: 0.05, green: 0.11, blue: 0.20, alpha: 1)
        morePanel.layer.borderWidth = 1
        morePanel.layer.borderColor = theme.cgColor
        morePanel.layer.cornerRadius = 10
        morePanel.isHidden = true
        morePanel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(morePanel)

        let moreItems: [(String, UInt8)] = [
            ("◐ 熄屏", ACT_SCREEN_OFF), ("☀ 亮屏", ACT_SCREEN_ON),
            ("＋ 音量+", ACT_VOL_UP), ("－ 音量-", ACT_VOL_DOWN)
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
                                       constant: prev == nil ? 6 : 0)
            ])
            prev = b
        }
        if let last = prev {
            NSLayoutConstraint.activate([last.bottomAnchor.constraint(equalTo: morePanel.bottomAnchor, constant: -6)])
        }
        NSLayoutConstraint.activate([morePanel.widthAnchor.constraint(equalToConstant: 120)])

        setupDevicePanel()
        applyLayout()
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
            devicePanel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            devicePanel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            devicePanel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 44),
            devicePanel.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -60),

            title.topAnchor.constraint(equalTo: devicePanel.topAnchor, constant: 12),
            title.leadingAnchor.constraint(equalTo: devicePanel.leadingAnchor, constant: 14),
            close.topAnchor.constraint(equalTo: devicePanel.topAnchor, constant: 8),
            close.trailingAnchor.constraint(equalTo: devicePanel.trailingAnchor, constant: -14),

            refresh.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 10),
            refresh.leadingAnchor.constraint(equalTo: devicePanel.leadingAnchor, constant: 14),
            allLabel.centerYAnchor.constraint(equalTo: refresh.centerYAnchor),
            allLabel.leadingAnchor.constraint(equalTo: refresh.trailingAnchor, constant: 14),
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
        default: return "circle"
        }
    }

    private func addCornerMarks(to v: UIView) {
        let c: CGFloat = 18, w: CGFloat = 3
        let positions: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (0, 0, w, c), (0, 0, c, w),              // 左上
            (v.bounds.width, 0, w, c), (v.bounds.width - c, 0, c, w) // 占位，实际用约束
        ]
        _ = positions
        // 用四个小 view + 约束定位角标
        let marks: [(NSLayoutConstraint.Attribute, NSLayoutConstraint.Attribute, CGFloat, CGFloat)] = [
            (.left, .top, 0, 0), (.right, .top, 0, 0),
            (.left, .bottom, 0, 0), (.right, .bottom, 0, 0)
        ]
        for (hA, vA, _, _) in marks {
            let m = UIView()
            m.backgroundColor = theme
            m.translatesAutoresizingMaskIntoConstraints = false
            v.addSubview(m)
            var hc: NSLayoutConstraint
            if hA == .left {
                hc = m.leadingAnchor.constraint(equalTo: v.leadingAnchor, constant: -1.5)
            } else {
                hc = m.trailingAnchor.constraint(equalTo: v.trailingAnchor, constant: 1.5)
            }
            var vc: NSLayoutConstraint
            if vA == .top {
                vc = m.topAnchor.constraint(equalTo: v.topAnchor, constant: -1.5)
            } else {
                vc = m.bottomAnchor.constraint(equalTo: v.bottomAnchor, constant: 1.5)
            }
            NSLayoutConstraint.activate([
                hc, vc, m.widthAnchor.constraint(equalToConstant: c),
                m.heightAnchor.constraint(equalToConstant: w)
            ])
            // 横向角标改成长条（旋转 90 度效果：宽18高3）
            if hA == .left || hA == .right {
                // 已是宽18高3
            }
        }
        // 竖向角标：宽3高18
        for m in v.subviews.suffix(4) {
            m.transform = CGAffineTransform(rotationAngle: .pi / 2)
        }
    }

    // MARK: - 布局切换（横屏：按钮左竖排+框右；竖屏：框上+按钮下）
    private func applyLayout() {
        // 先清除旧约束
        NSLayoutConstraint.deactivate(padContainer.constraints)
        NSLayoutConstraint.deactivate(buttonStack.constraints)
        NSLayoutConstraint.deactivate(view.constraints.filter {
            $0.firstItem === padContainer || $0.firstItem === buttonStack ||
            $0.secondItem === padContainer || $0.secondItem === buttonStack ||
            $0.firstItem === morePanel || $0.secondItem === morePanel
        })

        let topGuide = view.safeAreaLayoutGuide
        if isLandscapeTarget {
            // 按钮竖排左侧
            buttonStack.axis = .vertical
            NSLayoutConstraint.activate([
                buttonStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14),
                buttonStack.topAnchor.constraint(equalTo: topGuide.topAnchor, constant: 56),
                buttonStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -20),
                buttonStack.widthAnchor.constraint(equalToConstant: 56),
                padContainer.leadingAnchor.constraint(equalTo: buttonStack.trailingAnchor, constant: 12),
                padContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
                padContainer.topAnchor.constraint(equalTo: topGuide.topAnchor, constant: 56),
                padContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -20)
            ])
            morePanel.leadingAnchor.constraint(equalTo: buttonStack.trailingAnchor, constant: 8).isActive = true
            morePanel.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -24).isActive = true
        } else {
            // 按钮横排下方
            buttonStack.axis = .horizontal
            NSLayoutConstraint.activate([
                buttonStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14),
                buttonStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
                buttonStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -20),
                buttonStack.heightAnchor.constraint(equalToConstant: 56),
                padContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14),
                padContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
                padContainer.topAnchor.constraint(equalTo: topGuide.topAnchor, constant: 56),
                padContainer.bottomAnchor.constraint(equalTo: buttonStack.topAnchor, constant: -12)
            ])
            morePanel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14).isActive = true
            morePanel.bottomAnchor.constraint(equalTo: buttonStack.topAnchor, constant: -8).isActive = true
        }

        // 触控框在容器内按目标比例居中
        NSLayoutConstraint.deactivate(pad.constraints)
        let w = pad.widthAnchor.constraint(equalTo: padContainer.widthAnchor)
        let h = pad.heightAnchor.constraint(equalTo: padContainer.heightAnchor)
        w.priority = .defaultHigh
        h.priority = .defaultHigh
        let ratio = pad.widthAnchor.constraint(equalTo: pad.heightAnchor, multiplier: padRatio)
        NSLayoutConstraint.activate([
            w, h, ratio,
            pad.centerXAnchor.constraint(equalTo: padContainer.centerXAnchor),
            pad.centerYAnchor.constraint(equalTo: padContainer.centerYAnchor)
        ])
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // 比例变化时重新计算（容器尺寸确定后）
        applyLayout()
    }

    // MARK: - 按钮动作
    @objc private func buttonTapped(_ sender: UIButton) {
        if sender.tag == 255 {  // 更多
            morePanel.isHidden.toggle()
            return
        }
        morePanel.isHidden = true
        ble.send(action: UInt8(sender.tag), x1: 0, y1: 0, x2: 0, y2: 0)
        flash(sender)
    }

    @objc private func moreTapped(_ sender: UIButton) {
        morePanel.isHidden = true
        ble.send(action: UInt8(sender.tag), x1: 0, y1: 0, x2: 0, y2: 0)
    }

    private func flash(_ v: UIView) {
        let c = v.backgroundColor
        v.backgroundColor = theme
        UIView.animate(withDuration: 0.18) { v.backgroundColor = c }
    }

    // MARK: - 手势（只在触控框内生效）
    private func pointInPad(_ p: CGPoint) -> CGPoint? {
        let r = pad.convert(pad.bounds, to: view)
        return r.contains(p) ? p : nil
    }

    /// 屏幕坐标 → 目标屏幕归一化坐标（按框比例）
    private func normalize(_ p: CGPoint) -> (CGFloat, CGFloat) {
        let r = pad.convert(pad.bounds, to: view)
        let nx = (p.x - r.minX) / r.width
        let ny = (p.y - r.minY) / r.height
        return (max(0, min(1, nx)), max(0, min(1, ny)))
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let p = touches.first?.location(in: view), pointInPad(p) != nil else { return }
        touchStart = p
        touchStartTime = Date().timeIntervalSince1970
        longPressFired = false
        moveCursor(to: p)

        let (nx, ny) = normalize(p)
        ble.send(action: ACT_MOVE, x1: nx, y1: ny, x2: nx, y2: ny)

        longPressTimer?.invalidate()
        longPressTimer = Timer.scheduledTimer(withTimeInterval: 0.55, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            self.longPressFired = true
            let (x, y) = self.normalize(self.touchStart)
            self.ble.send(action: self.ACT_LONGPRESS, x1: x, y1: y, x2: x, y2: y)
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let p = touches.first?.location(in: view), pointInPad(p) != nil else { return }
        moveCursor(to: p)
        let dist = hypot(p.x - touchStart.x, p.y - touchStart.y)
        if dist > 12 {
            longPressTimer?.invalidate()
            longPressFired = true
        }
        let (nx, ny) = normalize(p)
        ble.send(action: ACT_MOVE, x1: nx, y1: ny, x2: nx, y2: ny)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let p = touches.first?.location(in: view) else { return }
        longPressTimer?.invalidate()
        let dist = hypot(p.x - touchStart.x, p.y - touchStart.y)
        let (nx1, ny1) = normalize(touchStart)
        let (nx2, ny2) = normalize(p)
        if !longPressFired && dist < 12 {
            ble.send(action: ACT_CLICK, x1: nx1, y1: ny1, x2: nx1, y2: ny1)
        } else if dist >= 12 {
            ble.send(action: ACT_SWIPE, x1: nx1, y1: ny1, x2: nx2, y2: ny2)
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        longPressTimer?.invalidate()
    }

    private func moveCursor(to p: CGPoint) {
        cursorView.alpha = 1
        let local = pad.convert(p, from: view)
        cursorView.center = local
    }

    /// App 支持横竖屏（跟随系统旋转）
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .all }
    override var shouldAutorotate: Bool { true }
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
