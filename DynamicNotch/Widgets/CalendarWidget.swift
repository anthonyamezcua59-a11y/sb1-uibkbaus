import SwiftUI

struct CalendarWidget: View {
    @EnvironmentObject var calendarManager: CalendarManager
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "calendar")
                    .font(.system(size: 16))
                    .foregroundColor(.blue)

                Text("Upcoming Events")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(NotchColors.foreground(for: colorScheme))

                Spacer()

                Button(action: { calendarManager.openCalendarApp() }) {
                    Image(systemName: "arrow.up.right.square")
                        .font(.system(size: 12))
                        .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))
                }
                .buttonStyle(.plain)
            }

            if !calendarManager.hasPermission {
                VStack(spacing: 8) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 24))
                        .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))

                    Text("Calendar Access Required")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(NotchColors.foreground(for: colorScheme))

                    Text("Enable calendar access in System Settings")
                        .font(.system(size: 10))
                        .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if calendarManager.upcomingEvents.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 24))
                        .foregroundColor(.green)

                    Text("No Upcoming Events")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(NotchColors.foreground(for: colorScheme))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(calendarManager.upcomingEvents) { event in
                            EventRow(event: event, colorScheme: colorScheme)
                                .onTapGesture {
                                    calendarManager.openEvent(event)
                                }
                        }
                    }
                }
            }
        }
    }
}

struct EventRow: View {
    let event: CalendarEvent
    let colorScheme: ColorScheme

    var body: some View {
        HStack(spacing: 12) {
            VStack(spacing: 2) {
                Text(monthDay)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))

                Text(day)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(NotchColors.foreground(for: colorScheme))
            }
            .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(NotchColors.foreground(for: colorScheme))
                    .lineLimit(1)

                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 10))

                    Text(timeString)
                        .font(.system(size: 10))
                }
                .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))
            }

            Spacer()
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.1))
        )
    }

    private var day: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd"
        return formatter.string(from: event.startDate)
    }

    private var monthDay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        return formatter.string(from: event.startDate).uppercased()
    }

    private var timeString: String {
        if event.isAllDay {
            return "All Day"
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: event.startDate)
    }
}
