import Foundation
import EventKit
import Combine

struct CalendarEvent: Identifiable {
    let id: String
    let title: String
    let startDate: Date
    let endDate: Date
    let isAllDay: Bool
    let calendar: String
}

class CalendarManager: ObservableObject {
    @Published var upcomingEvents: [CalendarEvent] = []
    @Published var hasPermission: Bool = false

    private let eventStore = EKEventStore()

    init() {
        requestAccess()
    }

    func requestAccess() {
        if #available(macOS 14.0, *) {
            eventStore.requestFullAccessToEvents { [weak self] granted, error in
                DispatchQueue.main.async {
                    self?.hasPermission = granted
                    if granted {
                        self?.loadUpcomingEvents()
                    }
                }
            }
        } else {
            eventStore.requestAccess(to: .event) { [weak self] granted, error in
                DispatchQueue.main.async {
                    self?.hasPermission = granted
                    if granted {
                        self?.loadUpcomingEvents()
                    }
                }
            }
        }
    }

    func loadUpcomingEvents() {
        guard hasPermission else { return }

        let calendar = Calendar.current
        let startDate = Date()
        guard let endDate = calendar.date(byAdding: .day, value: 7, to: startDate) else { return }

        let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: nil)
        let events = eventStore.events(matching: predicate)

        DispatchQueue.main.async {
            self.upcomingEvents = events.prefix(5).map { event in
                CalendarEvent(
                    id: event.eventIdentifier,
                    title: event.title,
                    startDate: event.startDate,
                    endDate: event.endDate,
                    isAllDay: event.isAllDay,
                    calendar: event.calendar.title
                )
            }
        }
    }

    func openCalendarApp() {
        if let url = URL(string: "x-apple-calendar://") {
            NSWorkspace.shared.open(url)
        }
    }

    func openEvent(_ event: CalendarEvent) {
        guard let ekEvent = eventStore.event(withIdentifier: event.id) else { return }

        let interval = ekEvent.startDate.timeIntervalSinceReferenceDate
        if let url = URL(string: "x-apple-calendar://ekevent/\(interval)") {
            NSWorkspace.shared.open(url)
        }
    }
}
