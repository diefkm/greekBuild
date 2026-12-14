//
//  NotificationManager.swift
//  greekBuild
//
//  Created by Dief Myoma on 9/4/26.
//

import Foundation
import UserNotifications

struct NotificationManager {
    private static let restTimerIdentifier = "greekBuild.restTimer"

    static func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func scheduleRestTimer(seconds: TimeInterval) {
        cancelRestTimer()
        guard seconds > 0 else { return }

        let content = UNMutableNotificationContent()
        content.title = "Rest Over!"
        content.body = "Time to start your next set."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        let request = UNNotificationRequest(identifier: restTimerIdentifier, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    static func cancelRestTimer() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [restTimerIdentifier])
    }
}
