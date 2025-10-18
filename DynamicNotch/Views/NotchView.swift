import SwiftUI

struct NotchView: View {
    @EnvironmentObject var notchState: NotchState
    @EnvironmentObject var musicManager: MusicPlayerManager
    @EnvironmentObject var calendarManager: CalendarManager
    @EnvironmentObject var notificationManager: NotificationManager
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: NotchDimensions.cornerRadius)
                .fill(NotchColors.background(for: colorScheme))
                .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)

            contentView
                .padding(12)
        }
        .frame(
            width: currentWidth,
            height: currentHeight
        )
        .animation(.notchSpring, value: notchState.displayMode)
        .animation(.notchSpring, value: notchState.isExpanded)
        .onHover { hovering in
            notchState.isHovering = hovering
            if hovering {
                notchState.cancelAutoHide()
            } else if notchState.isExpanded {
                notchState.startAutoHide(after: 2.0)
            }
        }
        .onTapGesture {
            handleTap()
        }
        .onChange(of: musicManager.isPlaying) { _, isPlaying in
            if isPlaying {
                notchState.setMode(.music, temporary: false)
                NotificationCenter.default.post(name: NSNotification.Name("NotchStateChanged"), object: nil)
            } else if notchState.displayMode == .music {
                notchState.collapse()
                NotificationCenter.default.post(name: NSNotification.Name("NotchStateChanged"), object: nil)
            }
        }
        .onChange(of: notificationManager.currentNotification) { _, notification in
            if notification != nil {
                notchState.setMode(.notification, temporary: true)
                NotificationCenter.default.post(name: NSNotification.Name("NotchStateChanged"), object: nil)
            }
        }
    }

    @ViewBuilder
    private var contentView: some View {
        switch notchState.displayMode {
        case .idle:
            idleView
        case .music, .expanded:
            MusicPlayerWidget()
        case .calendar:
            CalendarWidget()
        case .notification:
            NotificationWidget()
        }
    }

    private var idleView: some View {
        HStack(spacing: 8) {
            Image(systemName: "clock")
                .font(.system(size: 14))
            Text(currentTime)
                .font(.system(size: 14, weight: .medium))
        }
        .foregroundColor(NotchColors.foreground(for: colorScheme))
    }

    private var currentTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: Date())
    }

    private var currentWidth: CGFloat {
        switch notchState.displayMode {
        case .idle:
            return NotchDimensions.idleWidth
        case .music, .expanded:
            return notchState.isExpanded ? NotchDimensions.expandedWidth : NotchDimensions.idleWidth
        case .calendar, .notification:
            return NotchDimensions.expandedWidth
        }
    }

    private var currentHeight: CGFloat {
        switch notchState.displayMode {
        case .idle:
            return NotchDimensions.idleHeight
        case .music, .expanded:
            return notchState.isExpanded ? NotchDimensions.musicHeight : NotchDimensions.idleHeight
        case .calendar:
            return NotchDimensions.calendarHeight
        case .notification:
            return NotchDimensions.notificationHeight
        }
    }

    private func handleTap() {
        if notchState.displayMode == .idle {
            notchState.setMode(.expanded, temporary: false)
        } else if !notchState.isExpanded {
            notchState.expand()
        } else {
            notchState.collapse()
        }
        NotificationCenter.default.post(name: NSNotification.Name("NotchStateChanged"), object: nil)
    }
}
