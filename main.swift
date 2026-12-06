import UIKit

// KheangMenu — New Update
// Standalone interface app. Every control affects only this app's own
// preview illustration. No game connection, no injection, no external
// process access, no login.

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = ViewController()
        window?.makeKeyAndVisible()
        return true
    }
}

// MARK: - Settings

struct MenuSettings {
    var showLabels = true
    var showGuideFrame = true
    var showGrid = false
    var glowEffect = true
    var badgeIndex = 3 // 0 Rookie, 1 Elite, 2 Master, 3 Epic, 4 Legend
    var accentIndex = 0 // 0 purple, 1 magenta, 2 cyan, 3 gold
    var menuOpacity: Float = 0.96
    var fontSize: Float = 15
    var lineThickness: Float = 2

    static let key = "kheangmenu.settings.v1"

    func save() {
        let d = UserDefaults.standard
        d.set(showLabels, forKey: MenuSettings.key + ".labels")
        d.set(showGuideFrame, forKey: MenuSettings.key + ".frame")
        d.set(showGrid, forKey: MenuSettings.key + ".grid")
        d.set(glowEffect, forKey: MenuSettings.key + ".glow")
        d.set(badgeIndex, forKey: MenuSettings.key + ".badge")
        d.set(accentIndex, forKey: MenuSettings.key + ".accent")
        d.set(menuOpacity, forKey: MenuSettings.key + ".opacity")
        d.set(fontSize, forKey: MenuSettings.key + ".font")
        d.set(lineThickness, forKey: MenuSettings.key + ".line")
    }

    static func load() -> MenuSettings {
        let d = UserDefaults.standard
        guard d.object(forKey: MenuSettings.key + ".labels") != nil else { return MenuSettings() }
        var s = MenuSettings()
        s.showLabels = d.bool(forKey: MenuSettings.key + ".labels")
        s.showGuideFrame = d.bool(forKey: MenuSettings.key + ".frame")
        s.showGrid = d.bool(forKey: MenuSettings.key + ".grid")
        s.glowEffect = d.bool(forKey: MenuSettings.key + ".glow")
        s.badgeIndex = d.integer(forKey: MenuSettings.key + ".badge")
        s.accentIndex = d.integer(forKey: MenuSettings.key + ".accent")
        s.menuOpacity = d.float(forKey: MenuSettings.key + ".opacity")
        s.fontSize = d.float(forKey: MenuSettings.key + ".font")
        s.lineThickness = d.float(forKey: MenuSettings.key + ".line")
        if s.fontSize == 0 { s = MenuSettings() }
        return s
    }
}

let accentColors: [UIColor] = [
    UIColor(red: 0.545, green: 0.361, blue: 0.965, alpha: 1), // #8B5CF6 purple
    UIColor(red: 0.851, green: 0.275, blue: 0.937, alpha: 1), // magenta
    UIColor(red: 0.133, green: 0.773, blue: 0.918, alpha: 1), // cyan
    UIColor(red: 0.961, green: 0.729, blue: 0.188, alpha: 1)  // gold
]
let badgeNames = ["Rookie", "Elite", "Master", "Epic", "Legend"]

// MARK: - Preview (original code-drawn illustration)

class PreviewView: UIView {
    var settings = MenuSettings() { didSet { setNeedsDisplay() } }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let accent = accentColors[max(0, min(settings.accentIndex, accentColors.count - 1))]

        // Sky gradient
        let space = CGColorSpaceCreateDeviceRGB()
        let colors = [UIColor(red: 0.05, green: 0.03, blue: 0.10, alpha: 1).cgColor,
                      UIColor(red: 0.16, green: 0.07, blue: 0.30, alpha: 1).cgColor] as CFArray
        if let grad = CGGradient(colorsSpace: space, colors: colors, locations: [0, 1]) {
            ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: 0),
                                   end: CGPoint(x: 0, y: rect.height), options: [])
        }

        // Hills
        ctx.setFillColor(UIColor(red: 0.10, green: 0.06, blue: 0.20, alpha: 1).cgColor)
        let hill = UIBezierPath()
        hill.move(to: CGPoint(x: 0, y: rect.height * 0.78))
        hill.addQuadCurve(to: CGPoint(x: rect.width * 0.5, y: rect.height * 0.70),
                          controlPoint: CGPoint(x: rect.width * 0.25, y: rect.height * 0.60))
        hill.addQuadCurve(to: CGPoint(x: rect.width, y: rect.height * 0.80),
                          controlPoint: CGPoint(x: rect.width * 0.75, y: rect.height * 0.64))
        hill.addLine(to: CGPoint(x: rect.width, y: rect.height))
        hill.addLine(to: CGPoint(x: 0, y: rect.height))
        hill.close()
        hill.fill()

        let cx = rect.width * 0.5
        let ground = rect.height * 0.80
        let thickness = CGFloat(max(1, settings.lineThickness))

        // Guide frame around the figure
        if settings.showGuideFrame {
            let frameRect = CGRect(x: cx - 52, y: ground - 190, width: 104, height: 196)
            let frame = UIBezierPath(roundedRect: frameRect, cornerRadius: 10)
            accent.setStroke()
            frame.lineWidth = thickness
            if settings.glowEffect {
                ctx.setShadow(offset: .zero, blur: 12, color: accent.cgColor)
            }
            frame.stroke()
            ctx.setShadow(offset: .zero, blur: 0, color: nil)
        }

        // Abstract figure (original illustration, not a game character)
        ctx.setFillColor(UIColor(red: 0.85, green: 0.80, blue: 1.0, alpha: 1).cgColor)
        let head = UIBezierPath(ovalIn: CGRect(x: cx - 16, y: ground - 178, width: 32, height: 32))
        head.fill()
        let body = UIBezierPath(roundedRect: CGRect(x: cx - 20, y: ground - 140, width: 40, height: 78),
                                cornerRadius: 14)
        body.fill()
        ctx.setFillColor(accent.cgColor)
        let legs = UIBezierPath(roundedRect: CGRect(x: cx - 18, y: ground - 58, width: 36, height: 56),
                                cornerRadius: 10)
        legs.fill()

        // Grid overlay
        if settings.showGrid {
            ctx.setStrokeColor(UIColor.white.withAlphaComponent(0.14).cgColor)
            ctx.setLineWidth(1)
            var x: CGFloat = 0
            while x < rect.width {
                ctx.move(to: CGPoint(x: x, y: 0))
                ctx.addLine(to: CGPoint(x: x, y: rect.height))
                x += 36
            }
            var y: CGFloat = 0
            while y < rect.height {
                ctx.move(to: CGPoint(x: 0, y: y))
                ctx.addLine(to: CGPoint(x: rect.width, y: y))
                y += 36
            }
            ctx.strokePath()
        }

        // Annotation labels
        if settings.showLabels {
            let fontSize = CGFloat(max(10, settings.fontSize))
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: fontSize, weight: .semibold),
                .foregroundColor: UIColor.white
            ]
            let badge = badgeNames[max(0, min(settings.badgeIndex, badgeNames.count - 1))]
            (badge as NSString).draw(at: CGPoint(x: cx - 30, y: ground - 216), withAttributes: attrs)
            ("Preview" as NSString).draw(at: CGPoint(x: cx - 34, y: ground + 14), withAttributes: attrs)

            // Leader line from label to figure
            accent.setStroke()
            ctx.setLineWidth(thickness)
            ctx.move(to: CGPoint(x: cx, y: ground - 196))
            ctx.addLine(to: CGPoint(x: cx, y: ground - 184))
            ctx.strokePath()
        }
    }
}

// MARK: - Main view controller

class ViewController: UIViewController {
    var settings = MenuSettings.load()

    let preview = PreviewView()
    let menu = UIView()
    let menuBody = UIView()
    var menuWidthConstraint: NSLayoutConstraint!
    var collapsed = false

    let tabControl = UISegmentedControl(items: ["Main", "Settings", "Info"])
    let mainPage = UIView()
    let settingsPage = UIView()
    let infoPage = UIView()

    var labelsSwitch = UISwitch()
    var frameSwitch = UISwitch()
    var gridSwitch = UISwitch()
    var glowSwitch = UISwitch()
    let badgeControl = UISegmentedControl(items: badgeNames)
    var accentButtons: [UIButton] = []

    let opacitySlider = UISlider()
    let fontSlider = UISlider()
    let lineSlider = UISlider()
    let statusLabel = UILabel()
    let reopenButton = UIButton(type: .custom)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.035, green: 0.035, blue: 0.043, alpha: 1)

        preview.settings = settings
        preview.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(preview)
        NSLayoutConstraint.activate([
            preview.topAnchor.constraint(equalTo: view.topAnchor),
            preview.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            preview.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            preview.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        buildMenu()
        buildReopenButton()
        applySettingsToControls()
        showPage(0)
    }

    // MARK: Menu shell

    func buildMenu() {
        menu.backgroundColor = UIColor(red: 0.078, green: 0.078, blue: 0.098, alpha: 1)
        menu.layer.cornerRadius = 18
        menu.layer.borderWidth = 1
        menu.layer.borderColor = UIColor(red: 0.16, green: 0.16, blue: 0.20, alpha: 1).cgColor
        menu.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(menu)

        menuWidthConstraint = menu.widthAnchor.constraint(equalToConstant: 320)
        NSLayoutConstraint.activate([
            menu.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            menu.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            menuWidthConstraint
        ])

        // Header (drag handle)
        let header = UIView()
        header.translatesAutoresizingMaskIntoConstraints = false
        menu.addSubview(header)
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: menu.topAnchor),
            header.leadingAnchor.constraint(equalTo: menu.leadingAnchor),
            header.trailingAnchor.constraint(equalTo: menu.trailingAnchor),
            header.heightAnchor.constraint(equalToConstant: 56)
        ])
        let pan = UIPanGestureRecognizer(target: self, action: #selector(dragMenu(_:)))
        header.addGestureRecognizer(pan)

        if let logoPath = Bundle.main.path(forResource: "logo", ofType: "png"),
           let logo = UIImage(contentsOfFile: logoPath) {
            let iv = UIImageView(image: logo)
            iv.contentMode = .scaleAspectFit
            iv.translatesAutoresizingMaskIntoConstraints = false
            header.addSubview(iv)
            NSLayoutConstraint.activate([
                iv.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 12),
                iv.centerYAnchor.constraint(equalTo: header.centerYAnchor),
                iv.widthAnchor.constraint(equalToConstant: 36),
                iv.heightAnchor.constraint(equalToConstant: 36)
            ])
        }

        let title = UILabel()
        title.text = "KheangMenu — New Update"
        title.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        title.textColor = .white
        title.translatesAutoresizingMaskIntoConstraints = false
        header.addSubview(title)
        NSLayoutConstraint.activate([
            title.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 56),
            title.centerYAnchor.constraint(equalTo: header.centerYAnchor)
        ])

        let collapseBtn = UIButton(type: .system)
        collapseBtn.setTitle("▾", for: .normal)
        collapseBtn.titleLabel?.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        collapseBtn.tintColor = accentColors[settings.accentIndex]
        collapseBtn.translatesAutoresizingMaskIntoConstraints = false
        collapseBtn.addTarget(self, action: #selector(toggleCollapse), for: .touchUpInside)
        header.addSubview(collapseBtn)
        NSLayoutConstraint.activate([
            collapseBtn.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -10),
            collapseBtn.centerYAnchor.constraint(equalTo: header.centerYAnchor),
            collapseBtn.widthAnchor.constraint(equalToConstant: 36),
            collapseBtn.heightAnchor.constraint(equalToConstant: 36)
        ])

        // Body
        menuBody.translatesAutoresizingMaskIntoConstraints = false
        menu.addSubview(menuBody)
        NSLayoutConstraint.activate([
            menuBody.topAnchor.constraint(equalTo: header.bottomAnchor),
            menuBody.leadingAnchor.constraint(equalTo: menu.leadingAnchor),
            menuBody.trailingAnchor.constraint(equalTo: menu.trailingAnchor),
            menuBody.bottomAnchor.constraint(equalTo: menu.bottomAnchor)
        ])

        tabControl.selectedSegmentIndex = 0
        tabControl.translatesAutoresizingMaskIntoConstraints = false
        tabControl.addTarget(self, action: #selector(tabChanged), for: .valueChanged)
        menuBody.addSubview(tabControl)
        NSLayoutConstraint.activate([
            tabControl.topAnchor.constraint(equalTo: menuBody.topAnchor, constant: 6),
            tabControl.leadingAnchor.constraint(equalTo: menuBody.leadingAnchor, constant: 14),
            tabControl.trailingAnchor.constraint(equalTo: menuBody.trailingAnchor, constant: -14)
        ])

        for page in [mainPage, settingsPage, infoPage] {
            page.translatesAutoresizingMaskIntoConstraints = false
            menuBody.addSubview(page)
            NSLayoutConstraint.activate([
                page.topAnchor.constraint(equalTo: tabControl.bottomAnchor, constant: 10),
                page.leadingAnchor.constraint(equalTo: menuBody.leadingAnchor),
                page.trailingAnchor.constraint(equalTo: menuBody.trailingAnchor),
                page.bottomAnchor.constraint(equalTo: menuBody.bottomAnchor, constant: -12)
            ])
        }

        buildMainPage()
        buildSettingsPage()
        buildInfoPage()
    }

    func buildReopenButton() {
        if let logoPath = Bundle.main.path(forResource: "logo", ofType: "png"),
           let logo = UIImage(contentsOfFile: logoPath) {
            reopenButton.setImage(logo, for: .normal)
        }
        reopenButton.backgroundColor = UIColor(red: 0.078, green: 0.078, blue: 0.098, alpha: 0.92)
        reopenButton.layer.cornerRadius = 26
        reopenButton.layer.borderWidth = 1
        reopenButton.layer.borderColor = accentColors[settings.accentIndex].cgColor
        reopenButton.translatesAutoresizingMaskIntoConstraints = false
        reopenButton.isHidden = true
        reopenButton.addTarget(self, action: #selector(showMenuAgain), for: .touchUpInside)
        view.addSubview(reopenButton)
        NSLayoutConstraint.activate([
            reopenButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            reopenButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14),
            reopenButton.widthAnchor.constraint(equalToConstant: 52),
            reopenButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }

    // MARK: Pages

    func row(_ titleText: String, _ sw: UISwitch, in parent: UIView, top: CGFloat) {
        let label = UILabel()
        label.text = titleText
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 15)
        label.translatesAutoresizingMaskIntoConstraints = false
        parent.addSubview(label)
        sw.onTintColor = accentColors[settings.accentIndex]
        sw.translatesAutoresizingMaskIntoConstraints = false
        parent.addSubview(sw)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: parent.leadingAnchor, constant: 16),
            label.topAnchor.constraint(equalTo: parent.topAnchor, constant: top),
            sw.trailingAnchor.constraint(equalTo: parent.trailingAnchor, constant: -16),
            sw.centerYAnchor.constraint(equalTo: label.centerYAnchor)
        ])
        sw.addTarget(self, action: #selector(switchChanged), for: .valueChanged)
    }

    func buildMainPage() {
        row("Annotation Labels", labelsSwitch, in: mainPage, top: 8)
        row("Guide Frame", frameSwitch, in: mainPage, top: 56)
        row("Grid Overlay", gridSwitch, in: mainPage, top: 104)
        row("Glow Effect", glowSwitch, in: mainPage, top: 152)

        let badgeTitle = UILabel()
        badgeTitle.text = "Preview Badge"
        badgeTitle.textColor = .white
        badgeTitle.font = UIFont.systemFont(ofSize: 15)
        badgeTitle.translatesAutoresizingMaskIntoConstraints = false
        mainPage.addSubview(badgeTitle)
        badgeControl.translatesAutoresizingMaskIntoConstraints = false
        badgeControl.addTarget(self, action: #selector(badgeChanged), for: .valueChanged)
        mainPage.addSubview(badgeControl)
        NSLayoutConstraint.activate([
            badgeTitle.leadingAnchor.constraint(equalTo: mainPage.leadingAnchor, constant: 16),
            badgeTitle.topAnchor.constraint(equalTo: mainPage.topAnchor, constant: 204),
            badgeControl.leadingAnchor.constraint(equalTo: mainPage.leadingAnchor, constant: 14),
            badgeControl.trailingAnchor.constraint(equalTo: mainPage.trailingAnchor, constant: -14),
            badgeControl.topAnchor.constraint(equalTo: badgeTitle.bottomAnchor, constant: 8),
            badgeControl.heightAnchor.constraint(equalToConstant: 30),
            mainPage.heightAnchor.constraint(equalToConstant: 252)
        ])
    }

    func sliderRow(_ titleText: String, _ slider: UISlider, min: Float, max: Float,
                   in parent: UIView, top: CGFloat) {
        let label = UILabel()
        label.text = titleText
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 15)
        label.translatesAutoresizingMaskIntoConstraints = false
        parent.addSubview(label)
        slider.minimumValue = min
        slider.maximumValue = max
        slider.minimumTrackTintColor = accentColors[settings.accentIndex]
        slider.translatesAutoresizingMaskIntoConstraints = false
        slider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)
        parent.addSubview(slider)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: parent.leadingAnchor, constant: 16),
            label.topAnchor.constraint(equalTo: parent.topAnchor, constant: top),
            slider.leadingAnchor.constraint(equalTo: parent.leadingAnchor, constant: 16),
            slider.trailingAnchor.constraint(equalTo: parent.trailingAnchor, constant: -16),
            slider.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 2)
        ])
    }

    func buildSettingsPage() {
        let accentTitle = UILabel()
        accentTitle.text = "Accent Color"
        accentTitle.textColor = .white
        accentTitle.font = UIFont.systemFont(ofSize: 15)
        accentTitle.translatesAutoresizingMaskIntoConstraints = false
        settingsPage.addSubview(accentTitle)
        NSLayoutConstraint.activate([
            accentTitle.leadingAnchor.constraint(equalTo: settingsPage.leadingAnchor, constant: 16),
            accentTitle.topAnchor.constraint(equalTo: settingsPage.topAnchor, constant: 8)
        ])

        var x: CGFloat = 16
        for (i, color) in accentColors.enumerated() {
            let b = UIButton(type: .custom)
            b.backgroundColor = color
            b.layer.cornerRadius = 14
            b.tag = i
            b.translatesAutoresizingMaskIntoConstraints = false
            b.addTarget(self, action: #selector(accentTapped(_:)), for: .touchUpInside)
            settingsPage.addSubview(b)
            accentButtons.append(b)
            NSLayoutConstraint.activate([
                b.leadingAnchor.constraint(equalTo: settingsPage.leadingAnchor, constant: x),
                b.topAnchor.constraint(equalTo: accentTitle.bottomAnchor, constant: 8),
                b.widthAnchor.constraint(equalToConstant: 28),
                b.heightAnchor.constraint(equalToConstant: 28)
            ])
            x += 40
        }

        sliderRow("Menu Opacity", opacitySlider, min: 0.5, max: 1.0, in: settingsPage, top: 78)
        sliderRow("Font Size", fontSlider, min: 12, max: 20, in: settingsPage, top: 132)
        sliderRow("Line Thickness", lineSlider, min: 1, max: 5, in: settingsPage, top: 186)

        let saveBtn = makeButton("Save Settings", action: #selector(saveTapped))
        let resetBtn = makeButton("Reset All", action: #selector(resetTapped))
        let hideBtn = makeButton("Hide Menu", action: #selector(hideTapped))
        settingsPage.addSubview(saveBtn)
        settingsPage.addSubview(resetBtn)
        settingsPage.addSubview(hideBtn)
        NSLayoutConstraint.activate([
            saveBtn.leadingAnchor.constraint(equalTo: settingsPage.leadingAnchor, constant: 16),
            saveBtn.topAnchor.constraint(equalTo: settingsPage.topAnchor, constant: 244),
            saveBtn.widthAnchor.constraint(equalToConstant: 132),
            saveBtn.heightAnchor.constraint(equalToConstant: 38),
            resetBtn.trailingAnchor.constraint(equalTo: settingsPage.trailingAnchor, constant: -16),
            resetBtn.topAnchor.constraint(equalTo: saveBtn.topAnchor),
            resetBtn.widthAnchor.constraint(equalToConstant: 132),
            resetBtn.heightAnchor.constraint(equalToConstant: 38),
            hideBtn.centerXAnchor.constraint(equalTo: settingsPage.centerXAnchor),
            hideBtn.topAnchor.constraint(equalTo: saveBtn.bottomAnchor, constant: 10),
            hideBtn.widthAnchor.constraint(equalToConstant: 132),
            hideBtn.heightAnchor.constraint(equalToConstant: 38),
            settingsPage.heightAnchor.constraint(equalToConstant: 340)
        ])

        statusLabel.text = ""
        statusLabel.textColor = accentColors[settings.accentIndex]
        statusLabel.font = UIFont.systemFont(ofSize: 13)
        statusLabel.textAlignment = .center
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        settingsPage.addSubview(statusLabel)
        NSLayoutConstraint.activate([
            statusLabel.centerXAnchor.constraint(equalTo: settingsPage.centerXAnchor),
            statusLabel.topAnchor.constraint(equalTo: hideBtn.bottomAnchor, constant: 6)
        ])
    }

    func buildInfoPage() {
        let label = UILabel()
        label.numberOfLines = 0
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 14)
        label.text = """
        KheangMenu — New Update
        Version 1.0

        Standalone interface app with the original
        KheangZZ logo and purple theme.

        Every control changes only this app's own
        preview illustration. This app is not
        connected to any game and does not modify
        any other app.

        No login required.
        """
        label.translatesAutoresizingMaskIntoConstraints = false
        infoPage.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: infoPage.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: infoPage.trailingAnchor, constant: -16),
            label.topAnchor.constraint(equalTo: infoPage.topAnchor, constant: 8),
            infoPage.heightAnchor.constraint(equalToConstant: 252)
        ])
    }

    func makeButton(_ titleText: String, action: Selector) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(titleText, for: .normal)
        b.setTitleColor(.white, for: .normal)
        b.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        b.backgroundColor = accentColors[settings.accentIndex]
        b.layer.cornerRadius = 10
        b.translatesAutoresizingMaskIntoConstraints = false
        b.addTarget(self, action: action, for: .touchUpInside)
        return b
    }

    // MARK: Actions

    func showPage(_ index: Int) {
        mainPage.isHidden = index != 0
        settingsPage.isHidden = index != 1
        infoPage.isHidden = index != 2
    }

    @objc func tabChanged() { showPage(tabControl.selectedSegmentIndex) }

    func applySettingsToControls() {
        labelsSwitch.isOn = settings.showLabels
        frameSwitch.isOn = settings.showGuideFrame
        gridSwitch.isOn = settings.showGrid
        glowSwitch.isOn = settings.glowEffect
        badgeControl.selectedSegmentIndex = max(0, min(settings.badgeIndex, badgeNames.count - 1))
        opacitySlider.value = settings.menuOpacity
        fontSlider.value = settings.fontSize
        lineSlider.value = settings.lineThickness
        refreshAppearance()
    }

    func refreshAppearance() {
        menu.alpha = CGFloat(settings.menuOpacity)
        preview.settings = settings
        let accent = accentColors[max(0, min(settings.accentIndex, accentColors.count - 1))]
        for sw in [labelsSwitch, frameSwitch, gridSwitch, glowSwitch] { sw.onTintColor = accent }
        for s in [opacitySlider, fontSlider, lineSlider] { s.minimumTrackTintColor = accent }
        statusLabel.textColor = accent
        reopenButton.layer.borderColor = accent.cgColor
        for (i, b) in accentButtons.enumerated() {
            b.layer.borderWidth = i == settings.accentIndex ? 2 : 0
            b.layer.borderColor = UIColor.white.cgColor
        }
    }

    func persist() {
        settings.save()
        preview.settings = settings
    }

    @objc func switchChanged() {
        settings.showLabels = labelsSwitch.isOn
        settings.showGuideFrame = frameSwitch.isOn
        settings.showGrid = gridSwitch.isOn
        settings.glowEffect = glowSwitch.isOn
        persist()
    }

    @objc func badgeChanged() {
        settings.badgeIndex = badgeControl.selectedSegmentIndex
        persist()
    }

    @objc func sliderChanged() {
        settings.menuOpacity = opacitySlider.value
        settings.fontSize = fontSlider.value
        settings.lineThickness = lineSlider.value
        refreshAppearance()
        persist()
    }

    @objc func accentTapped(_ sender: UIButton) {
        settings.accentIndex = sender.tag
        refreshAppearance()
        persist()
    }

    @objc func saveTapped() {
        settings.save()
        statusLabel.text = "Settings saved ✓"
    }

    @objc func resetTapped() {
        settings = MenuSettings()
        applySettingsToControls()
        persist()
        statusLabel.text = "All settings reset ✓"
    }

    @objc func hideTapped() {
        menu.isHidden = true
        reopenButton.isHidden = false
    }

    @objc func showMenuAgain() {
        menu.isHidden = false
        reopenButton.isHidden = true
    }

    @objc func toggleCollapse() {
        collapsed.toggle()
        UIView.animate(withDuration: 0.25) {
            self.menuBody.isHidden = self.collapsed
            self.view.layoutIfNeeded()
        }
    }

    @objc func dragMenu(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: view)
        menu.center = CGPoint(x: menu.center.x + translation.x,
                              y: menu.center.y + translation.y)
        gesture.setTranslation(.zero, in: view)
    }
}
