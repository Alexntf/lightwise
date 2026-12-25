import ActivityKit
import AudioToolbox
import SwiftUI
import UserNotifications

/// Les instants d'une pose : un délai pour prendre le déclencheur, puis la pose.
struct BulbRun: Equatable {
    static let lead: TimeInterval = 3

    enum Phase: Equatable { case getReady(Int), exposing(remaining: TimeInterval), done }

    let duration: TimeInterval
    let startedAt: Date

    var opensAt: Date { startedAt.addingTimeInterval(Self.lead) }
    var closesAt: Date { opensAt.addingTimeInterval(duration) }

    func phase(at now: Date) -> Phase {
        if now < opensAt { return .getReady(Int(opensAt.timeIntervalSince(now).rounded(.up))) }
        if now < closesAt { return .exposing(remaining: closesAt.timeIntervalSince(now)) }
        return .done
    }
}

/// Compte la pose. Les instants sont des dates : rien ne dérive si l'écran se
/// verrouille. App en arrière-plan, une notification prévient à la fin.
@MainActor
final class BulbTimer: ObservableObject {
    @Published private(set) var run: BulbRun?

    private var alerts: Task<Void, Never>?
    private var activity: Activity<BulbTimerAttributes>?
    private static let notificationID = "bulb"

    /// À l'ouverture de l'écran : au démarrage, la question cacherait le décompte.
    static func askPermission() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
    }

    func start(_ duration: TimeInterval) {
        stop()
        let run = BulbRun(duration: duration, startedAt: .now)
        self.run = run
        alerts = Task {
            await notifyAtEnd(of: run)
            try? await Task.sleep(for: .seconds(run.opensAt.timeIntervalSinceNow))
            if Task.isCancelled { return }
            Self.signal(times: 1)
            try? await Task.sleep(for: .seconds(run.closesAt.timeIntervalSinceNow))
            if Task.isCancelled { return }
            // Au retour d'arrière-plan, la notification a déjà prévenu.
            if abs(run.closesAt.timeIntervalSinceNow) < 1.5 { Self.signal(times: 3) }
            endActivity()
        }
        if ActivityAuthorizationInfo().areActivitiesEnabled {
            activity = try? Activity.request(
                attributes: BulbTimerAttributes(),
                content: .init(state: .init(opensAt: run.opensAt, closesAt: run.closesAt), staleDate: run.closesAt))
        }
    }

    func stop() {
        alerts?.cancel()
        alerts = nil
        run = nil
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.notificationID])
        endActivity()
    }

    /// Un chrono resté affiché après la fermeture de l'app.
    static func clearLeftovers() {
        for activity in Activity<BulbTimerAttributes>.activities {
            Task { await activity.end(nil, dismissalPolicy: .immediate) }
        }
    }

    private func endActivity() {
        guard let activity else { return }
        self.activity = nil
        Task { await activity.end(nil, dismissalPolicy: .immediate) }
    }

    private func notifyAtEnd(of run: BulbRun) async {
        let left = run.closesAt.timeIntervalSinceNow
        guard left > 0 else { return }
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Fermez l'obturateur")
        content.sound = .default
        try? await UNUserNotificationCenter.current().add(.init(identifier: Self.notificationID, content: content,
                                    trigger: UNTimeIntervalNotificationTrigger(timeInterval: left, repeats: false)))
    }

    /// Son et vibration. En mode silencieux, la vibration reste.
    private static func signal(times: Int) {
        Task {
            for _ in 0..<times {
                AudioServicesPlayAlertSound(1057)
                AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
                try? await Task.sleep(for: .milliseconds(550))
            }
        }
    }
}
