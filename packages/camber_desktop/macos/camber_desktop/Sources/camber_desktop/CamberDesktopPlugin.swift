import Cocoa
import FlutterMacOS

public final class CamberDesktopPlugin: NSObject, FlutterPlugin {
  private weak var view: NSView?
  private let chrome = WindowChrome()
  private var monitor: Any?
  private var mouseDown: NSEvent?

  deinit {
    if let monitor = monitor { NSEvent.removeMonitor(monitor) }
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    let plugin = CamberDesktopPlugin()
    plugin.view = registrar.view
    // The Flutter channel can arrive after AppKit has advanced to mouseUp.
    plugin.monitor = NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown) { [weak plugin] event in
      if event.window === plugin?.view?.window { plugin?.mouseDown = event }
      return event
    }
    let channel = FlutterMethodChannel(name: "camber_desktop/window", binaryMessenger: registrar.messenger)
    registrar.addMethodCallDelegate(plugin, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let window = view?.window else {
      result(FlutterError(code: "no_window", message: "Flutter view is detached", details: nil))
      return
    }
    switch call.method {
    case "restore":
      chrome.reset()
    case "integrate":
      guard let args = call.arguments as? [String: Any],
            let x = args["x"] as? Double, let y = args["y"] as? Double,
            x.isFinite, y.isFinite, x >= 0, y >= 0,
            let visible = args["visible"] as? Bool else {
        result(FlutterError(code: "arguments", message: "Invalid title bar", details: nil))
        return
      }
      chrome.apply(to: window, inset: CGPoint(x: x, y: y), visible: visible)
    case "drag":
      if let event = mouseDown {
        mouseDown = nil
        chrome.handlePress(in: window, event: event)
      }
    default:
      result(FlutterMethodNotImplemented)
      return
    }
    result(nil)
  }
}
