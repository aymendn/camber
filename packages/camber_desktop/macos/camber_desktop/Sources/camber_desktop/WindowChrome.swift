import Cocoa

final class WindowChrome: NSObject {
  private weak var window: NSWindow?
  private var restore: (() -> Void)?
  private var offset = NSPoint.zero
  private var hidden = false
  private var transitioning = false

  private var spacing: [CGFloat] = []
  private var layingOut = false

  func reset() {
    NotificationCenter.default.removeObserver(self)
    restore?()
    restore = nil
    transitioning = false
    window = nil
  }

  func apply(to host: NSWindow, inset: CGPoint, visible: Bool) {
    if window !== host {
      reset()
      window = host
      configure(host)
    }
    offset = inset
    hidden = !visible
    layout()
  }

  func handlePress(in host: NSWindow, event: NSEvent) {
    guard !transitioning, !host.styleMask.contains(.fullScreen),
          event.window === host, event.type == .leftMouseDown else { return }
    if event.clickCount == 2 {
      // Zoom works even when the standard buttons are hidden.
      if host.styleMask.contains(.resizable) { host.zoom(nil) }
    } else if NSEvent.pressedMouseButtons & 1 != 0 {
      host.performDrag(with: event)
    }
  }

  private func buttons(_ window: NSWindow) -> [NSButton] {
    [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton].compactMap {
      window.standardWindowButton($0)
    }
  }

  private func configure(_ window: NSWindow) {
    let frame = window.frame
    let title = window.titleVisibility
    let transparent = window.titlebarAppearsTransparent
    let full = window.styleMask.contains(.fullSizeContentView)
    let original = buttons(window).map { ($0.frame.origin, $0.isHidden) }
    // Keep native spacing independent of any later, partially reset frames.
    spacing = original.map { $0.0.x - original[0].0.x }
    let height = buttons(window).first?.superview?.superview?.frame.height
    restore = { [weak self, weak window] in
      guard let self = self, let window = window else { return }
      let current = window.frame
      if let height = height { self.resizeBar(window, height) }
      for (button, state) in zip(self.buttons(window), original) {
        button.setFrameOrigin(state.0)
        button.isHidden = state.1
      }
      window.titleVisibility = title
      window.titlebarAppearsTransparent = transparent
      if !full {
        window.styleMask.remove(.fullSizeContentView)
        window.setFrame(current, display: true)
      }
    }
    window.styleMask.insert(.fullSizeContentView)
    window.titleVisibility = .hidden
    window.titlebarAppearsTransparent = true
    window.setFrame(frame, display: true)
    let controls = buttons(window)
    var watched: [NSView] = controls
    if let titleView = controls.first?.superview {
      watched.append(titleView)
      if let bar = titleView.superview { watched.append(bar) }
    }
    for view in watched {
      NotificationCenter.default.addObserver(
        self, selector: #selector(frameChanged(_:)), name: NSView.frameDidChangeNotification,
        object: view)
    }
    for name in [NSWindow.didEndLiveResizeNotification, NSWindow.didResizeNotification, NSWindow.didExitFullScreenNotification,
                 NSWindow.willEnterFullScreenNotification, NSWindow.didEnterFullScreenNotification,
                 NSWindow.willExitFullScreenNotification] {
      NotificationCenter.default.addObserver(self, selector: #selector(changed(_:)), name: name, object: window)
    }
  }

  @objc private func changed(_ note: Notification) {
    if note.name != NSWindow.didResizeNotification && note.name != NSWindow.didEndLiveResizeNotification {
      transitioning = note.name == NSWindow.willEnterFullScreenNotification ||
                      note.name == NSWindow.willExitFullScreenNotification
    }
    layout()
    frameChanged(note)
  }

  // AppKit can reposition individual controls after the window resize finishes.
  @objc private func frameChanged(_ note: Notification) {
    guard !layingOut, !pending else { return }
    pending = true
    DispatchQueue.main.async { [weak self] in
      self?.pending = false
      self?.layout()
    }
  }

  private var pending = false

  private func resizeBar(_ window: NSWindow, _ height: CGFloat) {
    guard let bar = buttons(window).first?.superview?.superview, let parent = bar.superview else { return }
    let target = NSRect(x: bar.frame.minX, y: parent.bounds.height - height,
                       width: bar.frame.width, height: height)
    if bar.frame != target { bar.frame = target }
    bar.layoutSubtreeIfNeeded()
  }

  private func layout() {
    guard !layingOut, restore != nil, let window = window, !transitioning,
          !window.styleMask.contains(.fullScreen) else { return }
    let controls = buttons(window)
    guard let first = controls.first, controls.count == spacing.count else { return }
    layingOut = true
    defer { layingOut = false }
    for button in controls where button.isHidden != hidden { button.isHidden = hidden }
    resizeBar(window, first.frame.height + 2 * offset.y)
    // Resolve each button in window coordinates, even if its parent moved.
    for (button, dx) in zip(controls, spacing) {
      guard let parent = button.superview else { continue }
      let rect = NSRect(x: offset.x + dx, y: window.frame.height - offset.y - button.frame.height,
                        width: button.frame.width, height: button.frame.height)
      let origin = parent.convert(rect, from: nil).origin
      if button.frame.origin != origin { button.setFrameOrigin(origin) }
    }
  }
}
