import Flutter
import UIKit
import UserNotifications
import XCTest

@testable import Runner

class RunnerTests: XCTestCase {

  func testExample() {
    // If you add code to the Runner application, consider adding tests here.
    // See https://developer.apple.com/documentation/xctest for more information about using XCTest.
  }

}

class TrackedRemindersTests: XCTestCase {
  private let calendar = Calendar.current

  private func payload(
    logged: Double = 0, isDaily: Bool = true, until: String? = nil, source: String = "steps"
  ) -> String {
    var json: [String: Any] = [
      "habitId": source == "steps" ? "outdoor_walk" : "sleep",
      "source": source,
      "goal": source == "steps" ? 5000 : 8,
      "logged": logged,
      "readingsPerUnit": source == "steps" ? 1 : 60,
      "decimals": source == "steps" ? 0 : 1,
      "isDaily": isDaily,
      "idle": ["title": "Your steps today", "body": "Goal 5,000"],
      "progress": ["title": "{value} so far", "body": "{left} to go"],
      "done": ["title": "{value} today", "body": "Goal hit"],
    ]
    json["until"] = until
    let data = try! JSONSerialization.data(withJSONObject: json)
    return TrackedReminderPayload.prefix + String(decoding: data, as: UTF8.self)
  }

  private func request(
    _ id: String, at date: Date, payload: String
  ) -> UNNotificationRequest {
    let content = UNMutableNotificationContent()
    content.title = "Your steps today"
    content.body = "Goal 5,000"
    content.userInfo = ["payload": payload, "NotificationId": Int(id) ?? 0]
    let trigger = UNCalendarNotificationTrigger(
      dateMatching: calendar.dateComponents(
        [.year, .month, .day, .hour, .minute, .second], from: date),
      repeats: false)
    return UNNotificationRequest(identifier: id, content: content, trigger: trigger)
  }

  private func evening(_ offset: Int) -> Date {
    let day = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: Date()))!
    return calendar.date(bySettingHour: 23, minute: 58, second: 0, of: day)!
  }

  func testStepsCopyUsesLiveCount() {
    let steps = TrackedReminderPayload(raw: payload())!
    XCTAssertEqual(steps.copy(for: steps.value(reading: 3240)).title, "3,240 so far")
    XCTAssertEqual(steps.copy(for: steps.value(reading: 3240)).body, "1,760 to go")
    XCTAssertEqual(steps.copy(for: steps.value(reading: 6120)).title, "6,120 today")
    XCTAssertEqual(steps.copy(for: 0).title, "Your steps today")
  }

  func testManualLogIsNotLowered() {
    let steps = TrackedReminderPayload(raw: payload(logged: 4000))!
    XCTAssertEqual(steps.value(reading: 1000), 4000)
  }

  func testSleepIsShownInHours() {
    let sleep = TrackedReminderPayload(raw: payload(source: "sleep"))!
    XCTAssertEqual(sleep.copy(for: sleep.value(reading: 394)).title, "6.5 so far")
    XCTAssertEqual(sleep.copy(for: sleep.value(reading: 394)).body, "1.5 to go")
  }

  func testOtherRemindersAreIgnored() {
    XCTAssertNil(TrackedReminderPayload(raw: "habit_reminder"))
    XCTAssertNil(TrackedReminderPayload(raw: "workout_alert"))
  }

  func testRemindersKeepGoingWithoutOpeningTheApp() {
    let pending = (0..<8).map {
      request(String(20000 + $0), at: evening($0), payload: payload(logged: 900))
    }
    let added = TrackedReminders.extensions(of: pending, now: Date())
    let days = added.compactMap(TrackedReminders.fireDate).map {
      calendar.dateComponents([.day], from: calendar.startOfDay(for: Date()), to: $0).day!
    }
    XCTAssertEqual(days.sorted(), [8, 9, 10, 11, 12, 13, 14])
    XCTAssertEqual(Set(added.map(\.identifier)).count, 7)
    XCTAssertTrue(added.allSatisfy { $0.content.title == "Your steps today" })
    XCTAssertEqual(
      TrackedReminderPayload(request: added[0])!.value(reading: 0), 0)
    XCTAssertTrue(
      TrackedReminders.extensions(of: pending + added, now: Date()).isEmpty)
  }

  func testRepeatsStopAtTheEndDate() {
    let last = calendar.dateComponents([.year, .month, .day], from: evening(8))
    let until = String(format: "%d-%02d-%02d", last.year!, last.month!, last.day!)
    let pending = (0..<4).map {
      request(String(20000 + $0), at: evening($0), payload: payload(until: until))
    }
    XCTAssertEqual(TrackedReminders.extensions(of: pending, now: Date()).count, 2)
  }

  func testBackgroundUpdateRewritesTodayAndDropsFinishedStreakAlert() throws {
    let center = UNUserNotificationCenter.current()
    center.removeAllPendingNotificationRequests()
    let asked = expectation(description: "authorization")
    center.requestAuthorization(options: [.alert, .provisional]) { _, _ in asked.fulfill() }
    wait(for: [asked], timeout: 10)

    let added = expectation(description: "added")
    added.expectedFulfillmentCount = 3
    for item in [
      request("20000", at: evening(0), payload: payload()),
      request("20001", at: evening(0), payload: payload(isDaily: false)),
      request("20002", at: evening(1), payload: payload()),
    ] {
      center.add(item) { error in
        XCTAssertNil(error)
        added.fulfill()
      }
    }
    wait(for: [added], timeout: 10)

    let updated = expectation(description: "updated")
    TrackedReminders.update(readings: ["steps": 6120], now: Date()) { updated.fulfill() }
    wait(for: [updated], timeout: 10)

    let read = expectation(description: "read")
    var pending: [String: UNNotificationRequest] = [:]
    center.getPendingNotificationRequests { requests in
      for item in requests { pending[item.identifier] = item }
      read.fulfill()
    }
    wait(for: [read], timeout: 10)
    center.removeAllPendingNotificationRequests()

    XCTAssertEqual(pending["20000"]?.content.title, "6,120 today")
    XCTAssertNotNil(pending["20000"]?.trigger)
    XCTAssertNil(pending["20001"])
    XCTAssertEqual(pending["20002"]?.content.title, "Your steps today")
    XCTAssertEqual(pending.count, 4)
  }
}
