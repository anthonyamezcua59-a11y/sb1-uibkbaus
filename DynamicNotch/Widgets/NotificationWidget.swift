import SwiftUI

struct NotificationWidget: View {
    @EnvironmentObject var notificationManager: NotificationManager
    @EnvironmentObject var notchState: NotchState
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        if let notification = notificationManager.currentNotification {
            HStack(spacing: 12) {
                Image(systemName: "bell.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.blue)
                    .padding(8)
                    .background(
                        Circle()
                            .fill(Color.blue.opacity(0.2))
                    )

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(notification.appName)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))

                        Spacer()

                        Text(timeAgo(from: notification.timestamp))
                            .font(.system(size: 9))
                            .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))
                    }

                    Text(notification.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(NotchColors.foreground(for: colorScheme))
                        .lineLimit(1)

                    Text(notification.body)
                        .font(.system(size: 11))
                        .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))
                        .lineLimit(2)
                }

                Spacer()

                Button(action: {
                    notificationManager.dismissCurrentNotification()
                    notchState.collapse()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))
                }
                .buttonStyle(.plain)
            }
            .transition(.move(edge: .top).combined(with: .opacity))
        } else {
            Text("No notifications")
                .font(.system(size: 12))
                .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))
        }
    }

    private func timeAgo(from date: Date) -> String {
        let seconds = Int(Date().timeIntervalSince(date))

        if seconds < 60 {
            return "now"
        } else if seconds < 3600 {
            let minutes = seconds / 60
            return "\(minutes)m ago"
        } else {
            let hours = seconds / 3600
            return "\(hours)h ago"
        }
    }
}
