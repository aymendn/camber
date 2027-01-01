import Cocoa

// Exercise AppKit directly in a logged-in macOS session.
let app = NSApplication.shared
let window = NSWindow(
  contentRect: NSRect(x: 100, y: 100, width: 640, height: 400),
  styleMask: [.titled, .closable, .miniaturizable, .resizable],
  backing: .buffered, defer: false)
let chrome = WindowChrome()
window.orderBack(nil)
defer { window.orderOut(nil) }
let original = window.frame
let controls = [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton]
  .map { window.standardWindowButton($0)! }
let origins = controls.map { $0.frame.origin }

func doubleClick() {
  let event = NSEvent.mouseEvent(
    with: .leftMouseDown, location: .zero, modifierFlags: [], timestamp: 0,
    windowNumber: window.windowNumber, context: nil, eventNumber: 1,
    clickCount: 2, pressure: 1)!
  chrome.handlePress(in: window, event: event)
  RunLoop.current.run(until: Date().addingTimeInterval(0.5))
  precondition(!window.styleMask.contains(.fullScreen))
}

func check(_ inset: CGPoint, _ visible: Bool) {
  for (index, button) in controls.enumerated() {
    let rect = button.convert(button.bounds, to: nil)
    precondition(button.isHidden == !visible)
    precondition(rect.minX == inset.x + origins[index].x - origins[0].x)
    precondition(window.frame.height - rect.maxY == inset.y)
  }
}

for visible in [true, false, true] {
  let inset = CGPoint(x: 32, y: 19)
  chrome.apply(to: window, inset: inset, visible: visible)
  precondition(window.frame == original)
  check(inset, visible)
  doubleClick()
  precondition(window.isZoomed)
  check(inset, visible)
  doubleClick()
  precondition(window.frame == original)
  check(inset, visible)
}
let resized = original.insetBy(dx: 20, dy: 20)
window.setFrame(resized, display: true)
RunLoop.current.run(until: Date().addingTimeInterval(0.1))
check(CGPoint(x: 32, y: 19), true)
chrome.reset()
precondition(window.frame == resized)
precondition(controls.map { $0.frame.origin } == origins)
precondition(!window.styleMask.contains(.fullSizeContentView))
print("Window chrome checks passed")

// Repeated integration and visibility changes can trigger a later AppKit layout.
for cycle in 0..<20 {
  let inset = CGPoint(x: [4, 16, 64][cycle % 3], y: [12, 17, 32][cycle % 3])
  for visible in [true, false, true] {
    chrome.apply(to: window, inset: inset, visible: visible)
    RunLoop.current.run(until: Date().addingTimeInterval(0.025))
    check(inset, visible)
  }
  // Simulate AppKit resetting one button independently after a layout pass.
  controls[2].setFrameOrigin(origins[2])
  RunLoop.current.run(until: Date().addingTimeInterval(0.025))
  check(inset, true)
  chrome.reset()
  RunLoop.current.run(until: Date().addingTimeInterval(0.025))
  precondition(controls.map { $0.frame.origin } == origins)
}
print("Repeated title bar toggle checks passed")
