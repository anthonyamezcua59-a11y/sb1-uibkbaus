import Cocoa
import SwiftUI

class NotchWindow: NSWindow {
    private let notchState = NotchState()
    private let musicManager = MusicPlayerManager()
    private let calendarManager = CalendarManager()
    private let notificationManager = NotificationManager()

    init() {
        let screenFrame = NSScreen.main?.frame ?? .zero
        let notchY = screenFrame.maxY - NotchDimensions.idleHeight - 10
        let notchX = (screenFrame.width - NotchDimensions.idleWidth) / 2

        let initialFrame = NSRect(
            x: notchX,
            y: notchY,
            width: NotchDimensions.idleWidth,
            height: NotchDimensions.idleHeight
        )

        super.init(
            contentRect: initialFrame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        self.isOpaque = false
        self.backgroundColor = .clear
        self.level = .statusBar
        self.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        self.hasShadow = true
        self.isMovableByWindowBackground = false

        let contentView = NotchView()
            .environmentObject(notchState)
            .environmentObject(musicManager)
            .environmentObject(calendarManager)
            .environmentObject(notificationManager)

        self.contentView = NSHostingView(rootView: contentView)

        setupObservers()
    }

    private func setupObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateWindowFrame),
            name: NSNotification.Name("NotchStateChanged"),
            object: nil
        )
    }

    @objc private func updateWindowFrame() {
        guard let screen = NSScreen.main else { return }

        let screenFrame = screen.frame
        var newSize = CGSize(width: NotchDimensions.idleWidth, height: NotchDimensions.idleHeight)

        switch notchState.displayMode {
        case .idle:
            newSize = CGSize(width: NotchDimensions.idleWidth, height: NotchDimensions.idleHeight)
        case .music:
            newSize = CGSize(
                width: notchState.isExpanded ? NotchDimensions.expandedWidth : NotchDimensions.idleWidth,
                height: notchState.isExpanded ? NotchDimensions.musicHeight : NotchDimensions.idleHeight
            )
        case .calendar:
            newSize = CGSize(width: NotchDimensions.expandedWidth, height: NotchDimensions.calendarHeight)
        case .notification:
            newSize = CGSize(width: NotchDimensions.expandedWidth, height: NotchDimensions.notificationHeight)
        case .expanded:
            newSize = CGSize(width: NotchDimensions.expandedWidth, height: NotchDimensions.musicHeight)
        }

        let newX = (screenFrame.width - newSize.width) / 2
        let newY = screenFrame.maxY - newSize.height - 10

        let newFrame = NSRect(x: newX, y: newY, width: newSize.width, height: newSize.height)

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.3
            context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            self.animator().setFrame(newFrame, display: true)
        }
    }

    func hasNotch() -> Bool {
        guard let screen = NSScreen.main else { return false }
        return screen.safeAreaInsets.top > 0
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
