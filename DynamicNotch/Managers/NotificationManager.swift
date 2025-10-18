import Foundation
import UserNotifications
import Combine

struct AppNotification: Identifiable {
    let id: String
    let title: String
    let body: String
    let appName: String
    let timestamp: Date
}

class NotificationManager: NSObject, ObservableObject {
    @Published var currentNotification: AppNotification?
    @Published var notificationHistory: [AppNotification] = []

    private var hideTimer: Timer?

    override init() {
        super.init()
        requestAuthorization()
        setupObservers()
    }

    private func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                DispatchQueue.main.async {
                    self.subscribeToNotifications()
                }
            }
        }
    }

    private func setupObservers() {
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(handleNotification),
            name: NSWorkspace.didActivateApplicationNotification,
            object: nil
        )
    }

    private func subscribeToNotifications() {
        UNUserNotificationCenter.current().delegate = self
    }

    @objc private func handleNotification(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let app = userInfo[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else {
            return
        }

        let appNotification = AppNotification(
            id: UUID().uuidString,
            title: "App Activated",
            body: "\(app.localizedName ?? "Unknown") is now active",
            appName: app.localizedName ?? "Unknown",
            timestamp: Date()
        )

        DispatchQueue.main.async {
            self.showNotification(appNotification)
        }
    }

    func showNotification(_ notification: AppNotification) {
        currentNotification = notification
        notificationHistory.insert(notification, at: 0)

        if notificationHistory.count > 10 {
            notificationHistory = Array(notificationHistory.prefix(10))
        }

        hideTimer?.invalidate()
        hideTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { [weak self] _ in
            DispatchQueue.main.async {
                self?.currentNotification = nil
            }
        }
    }

    func dismissCurrentNotification() {
        hideTimer?.invalidate()
        currentNotification = nil
    }

    func simulateNotification() {
        let notification = AppNotification(
            id: UUID().uuidString,
            title: "Test Notification",
            body: "This is a test notification from Dynamic Notch",
            appName: "Dynamic Notch",
            timestamp: Date()
        )
        showNotification(notification)
    }

    deinit {
        hideTimer?.invalidate()
        NSWorkspace.shared.notificationCenter.removeObserver(self)
    }
}

extension NotificationManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        let content = notification.request.content

        let appNotification = AppNotification(
            id: notification.request.identifier,
            title: content.title,
            body: content.body,
            appName: content.categoryIdentifier,
            timestamp: Date()
        )

        DispatchQueue.main.async {
            self.showNotification(appNotification)
        }

        completionHandler([])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        dismissCurrentNotification()
        completionHandler()
    }
}
