import AppKit
import CoreServices

final class AppDelegate: NSObject, NSApplicationDelegate {

    override init() {
        super.init()
        NSAppleEventManager.shared().setEventHandler(
            self,
            andSelector: #selector(handleGetURL(_:replyEvent:)),
            forEventClass: AEEventClass(kInternetEventClass),
            andEventID: AEEventID(kAEGetURL)
        )
    }

    func applicationDidFinishLaunching(_: Notification) {
        if CommandLine.arguments.contains("--uninstall") {
            let proc = Process()
            proc.executableURL = URL(fileURLWithPath:
                "/System/Library/Frameworks/CoreServices.framework" +
                "/Frameworks/LaunchServices.framework/Support/lsregister")
            proc.arguments = ["-u", Bundle.main.bundleURL.path]
            try? proc.run()
            proc.waitUntilExit()
            LSSetDefaultHandlerForURLScheme("http"  as CFString, "com.apple.Safari" as CFString)
            LSSetDefaultHandlerForURLScheme("https" as CFString, "com.apple.Safari" as CFString)
            NSApp.terminate(nil)
            return
        }
        LSRegisterURL(Bundle.main.bundleURL as CFURL, true)
    }

    @objc private func handleGetURL(_ event: NSAppleEventDescriptor,
                                    replyEvent _: NSAppleEventDescriptor) {
        guard let urlString = event.paramDescriptor(forKeyword: keyDirectObject)?.stringValue
        else { return }

        let safe = urlString
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")

        // Create a new Safari window on the current desktop (no prior activate —
        // that would switch to Safari's space). Then activate to bring it to front.
        let script = """
        tell application "Safari"
            set newDoc to make new document
            set URL of newDoc to "\(safe)"
            activate
        end tell
        """
        var error: NSDictionary?
        NSAppleScript(source: script)?.executeAndReturnError(&error)
        if error != nil {
            NSLog("SafariRedirect: AppleScript failed, falling back to NSWorkspace")
            if let url = URL(string: urlString) {
                NSWorkspace.shared.open(url)
            }
        }
        // Hide immediately so the app never lingers as frontmost and
        // does not interfere with cmd+tab focus after the redirect.
        NSApp.hide(nil)
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
