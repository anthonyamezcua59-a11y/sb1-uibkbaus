import Foundation
import SwiftUI

enum NotchDisplayMode {
    case idle
    case music
    case calendar
    case notification
    case expanded
}

class NotchState: ObservableObject {
    @Published var displayMode: NotchDisplayMode = .idle
    @Published var isExpanded: Bool = false
    @Published var isHovering: Bool = false
    @Published var autoHideEnabled: Bool = true

    private var autoHideTimer: Timer?

    func setMode(_ mode: NotchDisplayMode, temporary: Bool = false) {
        displayMode = mode
        isExpanded = mode != .idle

        cancelAutoHide()

        if temporary && autoHideEnabled {
            startAutoHide()
        }
    }

    func expand() {
        isExpanded = true
        cancelAutoHide()
    }

    func collapse() {
        if !isHovering {
            isExpanded = false
            displayMode = .idle
        }
    }

    func startAutoHide(after seconds: TimeInterval = 5.0) {
        cancelAutoHide()

        autoHideTimer = Timer.scheduledTimer(withTimeInterval: seconds, repeats: false) { [weak self] _ in
            DispatchQueue.main.async {
                self?.collapse()
            }
        }
    }

    func cancelAutoHide() {
        autoHideTimer?.invalidate()
        autoHideTimer = nil
    }
}
