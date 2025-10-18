import SwiftUI

struct SettingsView: View {
    @AppStorage("autoHideEnabled") private var autoHideEnabled = true
    @AppStorage("autoHideDelay") private var autoHideDelay = 5.0
    @AppStorage("showMusicWidget") private var showMusicWidget = true
    @AppStorage("showCalendarWidget") private var showCalendarWidget = true
    @AppStorage("showNotifications") private var showNotifications = true
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerSection

                Divider()

                generalSection

                Divider()

                widgetsSection

                Divider()

                appearanceSection

                Divider()

                aboutSection

                Spacer()
            }
            .padding(20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Dynamic Notch")
                .font(.system(size: 24, weight: .bold))

            Text("Customize your notch experience")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
        }
    }

    private var generalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("General")
                .font(.system(size: 16, weight: .semibold))

            Toggle("Auto-hide notch", isOn: $autoHideEnabled)
                .toggleStyle(.switch)

            if autoHideEnabled {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Auto-hide delay: \(Int(autoHideDelay))s")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)

                    Slider(value: $autoHideDelay, in: 1...10, step: 1)
                }
            }
        }
    }

    private var widgetsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Widgets")
                .font(.system(size: 16, weight: .semibold))

            Toggle("Music Player", isOn: $showMusicWidget)
                .toggleStyle(.switch)

            Toggle("Calendar Events", isOn: $showCalendarWidget)
                .toggleStyle(.switch)

            Toggle("Notifications", isOn: $showNotifications)
                .toggleStyle(.switch)
        }
    }

    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Appearance")
                .font(.system(size: 16, weight: .semibold))

            HStack {
                Text("Theme")
                    .font(.system(size: 13))

                Spacer()

                Text("System")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }

            Text("The notch automatically adapts to your system's light or dark mode.")
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About")
                .font(.system(size: 16, weight: .semibold))

            HStack {
                Text("Version")
                Spacer()
                Text("1.0.0")
                    .foregroundColor(.secondary)
            }
            .font(.system(size: 13))

            Text("Dynamic Notch brings the iPhone's Dynamic Island experience to your Mac.")
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
    }
}
