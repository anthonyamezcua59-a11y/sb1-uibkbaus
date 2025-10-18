import Foundation
import MediaPlayer
import Combine

class MusicPlayerManager: ObservableObject {
    @Published var isPlaying: Bool = false
    @Published var currentTrack: String = ""
    @Published var currentArtist: String = ""
    @Published var albumArt: NSImage?
    @Published var playbackTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var volume: Float = 0.5

    private var timer: Timer?
    private let musicPlayer = MPMusicPlayerController.systemMusicPlayer

    init() {
        setupNotifications()
        updateNowPlayingInfo()
        startTimer()
    }

    private func setupNotifications() {
        musicPlayer.beginGeneratingPlaybackNotifications()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(playbackStateChanged),
            name: .MPMusicPlayerControllerPlaybackStateDidChange,
            object: musicPlayer
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(nowPlayingItemChanged),
            name: .MPMusicPlayerControllerNowPlayingItemDidChange,
            object: musicPlayer
        )
    }

    @objc private func playbackStateChanged() {
        DispatchQueue.main.async {
            self.isPlaying = self.musicPlayer.playbackState == .playing
        }
    }

    @objc private func nowPlayingItemChanged() {
        updateNowPlayingInfo()
    }

    private func updateNowPlayingInfo() {
        DispatchQueue.main.async {
            guard let nowPlayingItem = self.musicPlayer.nowPlayingItem else {
                self.currentTrack = "No track playing"
                self.currentArtist = ""
                self.albumArt = nil
                self.duration = 0
                return
            }

            self.currentTrack = nowPlayingItem.title ?? "Unknown Track"
            self.currentArtist = nowPlayingItem.artist ?? "Unknown Artist"
            self.duration = nowPlayingItem.playbackDuration

            if let artwork = nowPlayingItem.artwork {
                self.albumArt = artwork.image(at: CGSize(width: 60, height: 60))
            } else {
                self.albumArt = nil
            }

            self.isPlaying = self.musicPlayer.playbackState == .playing
        }
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.playbackTime = self.musicPlayer.currentPlaybackTime
            }
        }
    }

    func togglePlayPause() {
        if isPlaying {
            musicPlayer.pause()
        } else {
            musicPlayer.play()
        }
        isPlaying.toggle()
    }

    func skipToNext() {
        musicPlayer.skipToNextItem()
        updateNowPlayingInfo()
    }

    func skipToPrevious() {
        musicPlayer.skipToPreviousItem()
        updateNowPlayingInfo()
    }

    func seek(to time: TimeInterval) {
        musicPlayer.currentPlaybackTime = time
        playbackTime = time
    }

    func setVolume(_ newVolume: Float) {
        volume = newVolume
    }

    deinit {
        timer?.invalidate()
        musicPlayer.endGeneratingPlaybackNotifications()
        NotificationCenter.default.removeObserver(self)
    }
}
