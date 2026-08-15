import AppKit
import Darwin

struct MirrorProfile {
    let id: String
    let title: String
    let detail: String
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let profiles = [
        MirrorProfile(id: "balanced", title: "균형 모드", detail: "60FPS · 1920 · 12Mbps · 20ms"),
        MirrorProfile(id: "quality", title: "최고 화질", detail: "60FPS · 원본 크기 · 20Mbps"),
        MirrorProfile(id: "latency", title: "초저지연", detail: "60FPS · 1600 · 버퍼 없음"),
        MirrorProfile(id: "performance", title: "120FPS 성능", detail: "120FPS · 1600 · 10ms"),
        MirrorProfile(id: "economy", title: "저부하 모드", detail: "45FPS · 1280 · 6Mbps")
    ]

    private var statusItem: NSStatusItem!
    private var profileItems: [NSMenuItem] = []
    private var panel: NSPanel!

    private var supportDirectory: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/scrcpy-auto", isDirectory: true)
    }

    private var modeFile: URL { supportDirectory.appendingPathComponent("mode") }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.setActivationPolicy(.regular)
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "미러링 ▾"
        statusItem.button?.toolTip = "scrcpy 미러링 모드"

        let menu = NSMenu()
        let heading = NSMenuItem(title: "미러링 모드", action: nil, keyEquivalent: "")
        heading.isEnabled = false
        menu.addItem(heading)
        menu.addItem(.separator())

        for (index, profile) in profiles.enumerated() {
            let item = NSMenuItem(title: profile.title, action: #selector(selectProfile(_:)), keyEquivalent: "")
            item.target = self
            item.tag = index
            item.toolTip = profile.detail
            menu.addItem(item)
            profileItems.append(item)
        }

        menu.addItem(.separator())
        let restart = NSMenuItem(title: "미러링 다시 시작", action: #selector(restartMirroring), keyEquivalent: "r")
        restart.target = self
        menu.addItem(restart)

        let quit = NSMenuItem(title: "메뉴 종료", action: #selector(quitMenu), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)

        statusItem.menu = menu
        refreshChecks()
        showControlPanel()
    }

    private func currentMode() -> String {
        guard let value = try? String(contentsOf: modeFile, encoding: .utf8) else { return "balanced" }
        return value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func refreshChecks() {
        let selected = currentMode()
        for (index, item) in profileItems.enumerated() {
            item.state = profiles[index].id == selected ? .on : .off
        }
    }

    @objc private func selectProfile(_ sender: NSMenuItem) { applyProfile(at: sender.tag) }
    @objc private func selectProfileButton(_ sender: NSButton) { applyProfile(at: sender.tag) }

    private func applyProfile(at index: Int) {
        let profile = profiles[index]
        do {
            try FileManager.default.createDirectory(at: supportDirectory, withIntermediateDirectories: true)
            try (profile.id + "\n").write(to: modeFile, atomically: true, encoding: .utf8)
            refreshChecks()
            restartMirroring()
        } catch {
            showError("모드 저장 실패: \(error.localizedDescription)")
        }
    }

    private func showControlPanel() {
        panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 360, height: 350),
            styleMask: [.titled, .closable, .utilityWindow],
            backing: .buffered,
            defer: false
        )
        panel.title = "미러링 모드"
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isReleasedWhenClosed = false

        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 10
        stack.edgeInsets = NSEdgeInsets(top: 18, left: 18, bottom: 18, right: 18)
        stack.translatesAutoresizingMaskIntoConstraints = false

        let heading = NSTextField(labelWithString: "사용할 미러링 모드를 선택하세요")
        heading.font = .boldSystemFont(ofSize: 15)
        stack.addArrangedSubview(heading)

        for (index, profile) in profiles.enumerated() {
            let button = NSButton(title: "\(profile.title)  —  \(profile.detail)", target: self, action: #selector(selectProfileButton(_:)))
            button.tag = index
            button.bezelStyle = .rounded
            button.alignment = .left
            button.widthAnchor.constraint(equalToConstant: 324).isActive = true
            stack.addArrangedSubview(button)
        }

        let restart = NSButton(title: "현재 모드로 다시 시작", target: self, action: #selector(restartMirroring))
        restart.bezelStyle = .rounded
        restart.widthAnchor.constraint(equalToConstant: 324).isActive = true
        stack.addArrangedSubview(restart)

        let content = NSView()
        content.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            stack.topAnchor.constraint(equalTo: content.topAnchor),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: content.bottomAnchor)
        ])
        panel.contentView = content

        if let screen = NSScreen.main?.visibleFrame {
            panel.setFrameOrigin(NSPoint(x: screen.maxX - panel.frame.width - 20, y: screen.maxY - panel.frame.height - 20))
        }

        panel.makeKeyAndOrderFront(nil)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    @objc private func restartMirroring() {
        run("/usr/bin/pkill", ["-x", "scrcpy"])
        run("/bin/launchctl", ["kickstart", "-k", "gui/\(getuid())/com.kimbumjoo.scrcpy-auto"])
    }

    private func run(_ executable: String, _ arguments: [String]) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        do {
            try process.run()
            process.waitUntilExit()
        } catch {
            showError("미러링 재시작 실패: \(error.localizedDescription)")
        }
    }

    private func showError(_ message: String) {
        let alert = NSAlert()
        alert.messageText = "scrcpy 모드 설정"
        alert.informativeText = message
        alert.alertStyle = .warning
        alert.runModal()
    }

    @objc private func quitMenu() { NSApplication.shared.terminate(nil) }
}

let application = NSApplication.shared
let applicationDelegate = AppDelegate()
application.delegate = applicationDelegate
application.run()
