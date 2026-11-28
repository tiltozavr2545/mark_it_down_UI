import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    let updates = FlutterMethodChannel(
      name: "markitdown_ui/update",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    )
    updates.setMethodCallHandler { call, result in
      switch call.method {
      case "version":
        result(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString"))
      case "openInstaller":
        guard let path = call.arguments as? String, path.hasSuffix(".dmg") else {
          result(FlutterError(code: "invalid_installer", message: nil, details: nil))
          return
        }
        if NSWorkspace.shared.open(URL(fileURLWithPath: path)) {
          result(nil)
        } else {
          result(FlutterError(code: "installer_unavailable", message: nil, details: nil))
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    super.awakeFromNib()
  }
}
