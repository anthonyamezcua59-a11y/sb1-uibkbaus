import SwiftUI

struct MusicPlayerWidget: View {
    @EnvironmentObject var musicManager: MusicPlayerManager
    @EnvironmentObject var notchState: NotchState
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        if notchState.isExpanded {
            expandedView
        } else {
            compactView
        }
    }

    private var compactView: some View {
        HStack(spacing: 8) {
            if let albumArt = musicManager.albumArt {
                Image(nsImage: albumArt)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 24, height: 24)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            } else {
                Image(systemName: "music.note")
                    .font(.system(size: 14))
                    .foregroundColor(NotchColors.foreground(for: colorScheme))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(musicManager.currentTrack)
                    .font(.system(size: 12, weight: .medium))
                    .lineLimit(1)
                Text(musicManager.currentArtist)
                    .font(.system(size: 10))
                    .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))
                    .lineLimit(1)
            }

            Spacer()

            Button(action: { musicManager.togglePlayPause() }) {
                Image(systemName: musicManager.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 12))
                    .foregroundColor(NotchColors.foreground(for: colorScheme))
            }
            .buttonStyle(.plain)
        }
        .foregroundColor(NotchColors.foreground(for: colorScheme))
    }

    private var expandedView: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                if let albumArt = musicManager.albumArt {
                    Image(nsImage: albumArt)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 60, height: 60)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 60, height: 60)
                        .overlay(
                            Image(systemName: "music.note")
                                .font(.system(size: 24))
                                .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))
                        )
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(musicManager.currentTrack)
                        .font(.system(size: 14, weight: .semibold))
                        .lineLimit(1)
                        .foregroundColor(NotchColors.foreground(for: colorScheme))

                    Text(musicManager.currentArtist)
                        .font(.system(size: 12))
                        .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))
                        .lineLimit(1)

                    Spacer()
                }

                Spacer()
            }

            VStack(spacing: 8) {
                ProgressView(value: musicManager.playbackTime, total: max(musicManager.duration, 1))
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))

                HStack {
                    Text(formatTime(musicManager.playbackTime))
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))

                    Spacer()

                    Text(formatTime(musicManager.duration))
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(NotchColors.secondaryForeground(for: colorScheme))
                }
            }

            HStack(spacing: 24) {
                Button(action: { musicManager.skipToPrevious() }) {
                    Image(systemName: "backward.fill")
                        .font(.system(size: 18))
                        .foregroundColor(NotchColors.foreground(for: colorScheme))
                }
                .buttonStyle(.plain)

                Button(action: { musicManager.togglePlayPause() }) {
                    Image(systemName: musicManager.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(NotchColors.foreground(for: colorScheme))
                }
                .buttonStyle(.plain)

                Button(action: { musicManager.skipToNext() }) {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 18))
                        .foregroundColor(NotchColors.foreground(for: colorScheme))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
