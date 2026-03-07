import Cocoa
import SwiftUI

private enum Defaults {
    static let texture = "selectedTexture"
    static let intensity = "selectedIntensity"
    static let enabled = "overlayEnabled"
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var overlayWindows: [NSWindow] = []
    private var currentTexture: TextureType = .paper
    private var currentIntensity: Intensity = .medium
    private var isOverlayEnabled = true

    func applicationDidFinishLaunching(_ notification: Notification) {
        loadSettings()
        setupMenuBar()
        createOverlayWindows()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenConfigurationChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    // MARK: - Persistence
    private func loadSettings() {
        let ud = UserDefaults.standard
        if let t = TextureType(rawValue: ud.integer(forKey: Defaults.texture)) {
            currentTexture = t
        }
        if let i = Intensity(rawValue: ud.integer(forKey: Defaults.intensity)) {
            currentIntensity = i
        }
        if ud.object(forKey: Defaults.enabled) != nil {
            isOverlayEnabled = ud.bool(forKey: Defaults.enabled)
        }
    }

    private func saveSettings() {
        let ud = UserDefaults.standard
        ud.set(currentTexture.rawValue, forKey: Defaults.texture)
        ud.set(currentIntensity.rawValue, forKey: Defaults.intensity)
        ud.set(isOverlayEnabled, forKey: Defaults.enabled)
    }

    // MARK: - Menu Bar
    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "eye.fill", accessibilityDescription: "YourEyesWillThankYou")
        }

        rebuildMenu()
    }

    private func rebuildMenu() {
        let menu = NSMenu()

        // Toggle
        let toggleItem = NSMenuItem(
            title: isOverlayEnabled ? "Disable Overlay" : "Enable Overlay",
            action: #selector(toggleOverlay),
            keyEquivalent: "d"
        )
        toggleItem.target = self
        menu.addItem(toggleItem)

        menu.addItem(NSMenuItem.separator())

        // Texture submenu
        let textureMenu = NSMenu()
        for texture in TextureType.allCases {
            let item = NSMenuItem(
                title: texture.name,
                action: #selector(selectTexture(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.tag = texture.rawValue
            item.state = texture == currentTexture ? .on : .off
            textureMenu.addItem(item)
        }

        let textureMenuItem = NSMenuItem(title: "Texture", action: nil, keyEquivalent: "")
        textureMenuItem.submenu = textureMenu
        menu.addItem(textureMenuItem)

        // Intensity submenu
        let intensityMenu = NSMenu()
        for level in Intensity.allCases {
            let item = NSMenuItem(
                title: level.name,
                action: #selector(selectIntensity(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.tag = level.rawValue
            item.state = level == currentIntensity ? .on : .off
            intensityMenu.addItem(item)
        }

        let intensityMenuItem = NSMenuItem(title: "Intensity", action: nil, keyEquivalent: "")
        intensityMenuItem.submenu = intensityMenu
        menu.addItem(intensityMenuItem)

        menu.addItem(NSMenuItem.separator())

        // Quit
        let quitItem = NSMenuItem(
            title: "Quit YourEyesWillThankYou",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    // MARK: - Overlay Windows
    private func createOverlayWindows() {
        for window in overlayWindows {
            window.orderOut(nil)
        }
        overlayWindows.removeAll()

        for screen in NSScreen.screens {
            let window = makeOverlayWindow(for: screen)
            overlayWindows.append(window)
        }
    }

    private func makeOverlayWindow(for screen: NSScreen) -> NSWindow {
        let frame = screen.frame

        let window = NSWindow(
            contentRect: frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false,
            screen: screen
        )

        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = false
        window.level = .screenSaver
        window.ignoresMouseEvents = true
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.sharingType = .none
        window.animationBehavior = .none

        let overlayView = OverlayView(
            textureType: currentTexture,
            intensity: currentIntensity,
            screenSize: frame.size
        )
        window.contentView = NSHostingView(rootView: overlayView)

        if isOverlayEnabled {
            window.orderFrontRegardless()
        }

        return window
    }

    // MARK: - Actions
    @objc private func toggleOverlay() {
        isOverlayEnabled.toggle()
        if isOverlayEnabled {
            overlayWindows.forEach { $0.orderFrontRegardless() }
        } else {
            overlayWindows.forEach { $0.orderOut(nil) }
        }
        saveSettings()
        rebuildMenu()
    }

    @objc private func selectTexture(_ sender: NSMenuItem) {
        guard let texture = TextureType(rawValue: sender.tag) else { return }
        currentTexture = texture
        createOverlayWindows()
        saveSettings()
        rebuildMenu()
    }

    @objc private func selectIntensity(_ sender: NSMenuItem) {
        guard let level = Intensity(rawValue: sender.tag) else { return }
        currentIntensity = level
        createOverlayWindows()
        saveSettings()
        rebuildMenu()
    }

    @objc private func screenConfigurationChanged() {
        createOverlayWindows()
    }
}
