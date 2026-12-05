import VoicedCore
import AppKit
import SwiftUI

@main
struct VoicedApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var transcriber = TranscriptionController()

    init() {
        // Must run before the controller loads settings and history from `~/.voiced`.
        VoicedDirectory.migrateLegacyData()
    }

    static let mainWindowID = "main"

    var body: some Scene {
        WindowGroup(id: Self.mainWindowID) {
            ContentView(controller: transcriber)
                .frame(minWidth: 360, minHeight: 360)
                .modifier(MainWindowOpenerRegistration(appDelegate: appDelegate))
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 380, height: 720)
        .commands {
            // In the application menu, under "About Voiced".
            CommandGroup(after: .appInfo) {
                Button(transcriber.strings.installCommand) {
                    installCommandLineTool()
                }
            }
        }
    }

    /// Installs the `voiced` shell command and reports the outcome in an alert. A dismissed
    /// password prompt is silent.
    private func installCommandLineTool() {
        let strings = transcriber.strings
        let alert = NSAlert()
        do {
            try CommandLineTool.install()
            alert.messageText = strings.commandInstalled(at: CommandLineTool.installPath)
        } catch CommandLineTool.InstallError.cancelled {
            return
        } catch CommandLineTool.InstallError.notAnAppBundle {
            alert.alertStyle = .warning
            alert.messageText = strings.commandNeedsAppBundle
        } catch {
            alert.alertStyle = .warning
            let detail = if case CommandLineTool.InstallError.failed(let message) = error { message } else { error.localizedDescription }
            alert.messageText = strings.commandInstallFailed(detail)
        }
        alert.runModal()
    }
}

/// Hands the scene's `openWindow` action to the app delegate, which has no SwiftUI environment
/// of its own but must open a window when the Dock icon is clicked with none left.
private struct MainWindowOpenerRegistration: ViewModifier {
    let appDelegate: AppDelegate
    @Environment(\.openWindow) private var openWindow

    func body(content: Content) -> some View {
        content.onAppear {
            let openWindow = openWindow
            appDelegate.openMainWindow = { openWindow(id: VoicedApp.mainWindowID) }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    /// Opens a new main window. Set by the first main window to appear.
    var openMainWindow: (() -> Void)?

    /// A Dock click (or `open` on the running app) brings the main window back. SwiftUI's own
    /// reopen handling did nothing once the window had been closed, so this does it: a minimized
    /// or hidden main window is shown again, and a new one is opened when none is left.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        let mainWindows = NSApp.windows.filter { $0.canBecomeMain && $0.parent == nil }
        if let window = mainWindows.first(where: \.isVisible) ?? mainWindows.first(where: \.isMiniaturized) {
            if window.isMiniaturized { window.deminiaturize(nil) }
            window.makeKeyAndOrderFront(nil)
        } else {
            openMainWindow?()
        }
        return false
    }

    /// Comes to the front on launch. Started by `open` from a terminal, as `voiced` and the
    /// scripts do, the app would otherwise open behind the terminal that keeps the focus.
    func applicationDidFinishLaunching(_ notification: Notification) {
        // SwiftUI creates the main window only after launch has finished.
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            guard let window = Self.closeExtraWindows() else { return }
            window.makeKeyAndOrderFront(nil)
            // macOS 14 may decline the activation; this still raises the window.
            window.orderFrontRegardless()
        }
    }

    /// Keeps a single main window: the key window, or else the first visible one, survives and
    /// every other visible main-capable window is closed. Returns the surviving window, or the
    /// first main-capable window when none is on screen yet.
    @discardableResult
    static func closeExtraWindows() -> NSWindow? {
        let candidates = NSApp.windows.filter { $0.canBecomeMain }
        let visible = candidates.filter(\.isVisible)
        guard let kept = visible.first(where: \.isKeyWindow) ?? visible.first ?? candidates.first else { return nil }
        for window in visible where window !== kept {
            window.close()
        }
        return kept
    }
}
