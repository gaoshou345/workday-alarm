import Foundation
import Combine

@MainActor
final class AlarmStore: ObservableObject {
    @Published var alarms: [Alarm] = [] {
        didSet {
            guard !isLoading else { return }
            persist()
            reschedule()
        }
    }

    @Published var notificationsDenied = false

    private var isLoading = false
    private static let storageKey = "alarms.v1"

    init() {
        load()
    }

    var sorted: [Alarm] {
        alarms.sorted { ($0.hour, $0.minute) < ($1.hour, $1.minute) }
    }

    func start() {
        Task {
            let granted = await AlarmScheduler.shared.requestAuthorizationIfNeeded()
            notificationsDenied = !granted
            reschedule()
        }
    }

    func handleBecameActive() {
        Task {
            let status = await AlarmScheduler.shared.authorizationStatus()
            notificationsDenied = status == .denied
            reschedule()
        }
    }

    func add(_ alarm: Alarm) {
        alarms.append(alarm)
    }

    func update(_ alarm: Alarm) {
        guard let index = alarms.firstIndex(where: { $0.id == alarm.id }) else { return }
        alarms[index] = alarm
    }

    func delete(ids: Set<UUID>) {
        alarms.removeAll { ids.contains($0.id) }
    }

    func toggle(_ alarm: Alarm, enabled: Bool) {
        guard let index = alarms.firstIndex(where: { $0.id == alarm.id }) else { return }
        alarms[index].isEnabled = enabled
    }

    func reschedule() {
        let snapshot = alarms
        Task { await AlarmScheduler.shared.reschedule(alarms: snapshot) }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(alarms) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: Self.storageKey),
              let saved = try? JSONDecoder().decode([Alarm].self, from: data) else {
            return
        }
        isLoading = true
        alarms = saved
        isLoading = false
    }
}
