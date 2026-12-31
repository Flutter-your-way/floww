import HealthKit
import UIKit
import UserNotifications

struct TrackedReminderPayload {
  static let prefix = "habit_reminder|"
  static let userInfoKey = "payload"

  private(set) var json: [String: Any]

  init?(raw: String) {
    guard raw.hasPrefix(Self.prefix),
      let data = raw.dropFirst(Self.prefix.count).data(using: .utf8),
      let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
      json["habitId"] is String
    else { return nil }
    self.json = json
  }

  init?(request: UNNotificationRequest) {
    guard let raw = request.content.userInfo[Self.userInfoKey] as? String else { return nil }
    self.init(raw: raw)
  }

  var habitId: String { json["habitId"] as? String ?? "" }
  var source: String { json["source"] as? String ?? "" }
  var isDaily: Bool { json["isDaily"] as? Bool ?? false }
  var until: String? { json["until"] as? String }

  private var goal: Double { number("goal") }
  private var logged: Double { number("logged") }
  private var decimals: Int { Int(number("decimals")) }
  private var readingsPerUnit: Double { max(number("readingsPerUnit"), 1) }

  var raw: String? {
    guard let data = try? JSONSerialization.data(withJSONObject: json) else { return nil }
    return Self.prefix + String(decoding: data, as: UTF8.self)
  }

  func withoutLogged() -> TrackedReminderPayload {
    var copy = self
    copy.json["logged"] = 0
    return copy
  }

  func value(reading: Double) -> Double {
    max(reading / readingsPerUnit, logged)
  }

  func isDone(_ value: Double) -> Bool {
    goal > 0 && value >= goal
  }

  func copy(for value: Double) -> (title: String, body: String) {
    let key = value <= 0 ? "idle" : isDone(value) ? "done" : "progress"
    let template = json[key] as? [String: Any] ?? [:]
    let scale = pow(10, Double(decimals))
    let shown = (value * scale).rounded(.down) / scale
    let left = max(goal - shown, 0)
    func fill(_ text: Any?) -> String {
      (text as? String ?? "")
        .replacingOccurrences(of: "{value}", with: format(shown))
        .replacingOccurrences(of: "{left}", with: format(left))
    }
    return (fill(template["title"]), fill(template["body"]))
  }

  private func format(_ value: Double) -> String {
    let formatter = NumberFormatter()
    formatter.locale = Locale(identifier: "en_US")
    formatter.numberStyle = .decimal
    formatter.maximumFractionDigits = decimals
    return formatter.string(from: NSNumber(value: value)) ?? ""
  }

  private func number(_ key: String) -> Double {
    (json[key] as? NSNumber)?.doubleValue ?? 0
  }
}

enum TrackedReminders {
  private static let connectedKey = "flutter.health_connected"
  private static let notificationIdKey = "NotificationId"
  private static let firstExtraId = 21000
  private static let repeatDays = 7
  private static let horizonDays = 14
  private static let maxPending = 60
  private static let sleepLeadHours = 12
  private static let secondsPerMinute = 60.0
  private static let store = HKHealthStore()
  private static var isObserving = false

  private static var isConnected: Bool {
    UserDefaults.standard.bool(forKey: connectedKey)
  }

  private static var observedTypes: [HKSampleType] {
    [
      HKObjectType.quantityType(forIdentifier: .stepCount),
      HKObjectType.categoryType(forIdentifier: .sleepAnalysis),
    ].compactMap { $0 }
  }

  static func resumeIfConnected() {
    if isConnected { start() }
  }

  static func start() {
    guard HKHealthStore.isHealthDataAvailable(), !isObserving else { return }
    isObserving = true
    for type in observedTypes {
      let query = HKObserverQuery(sampleType: type, predicate: nil) { _, completion, error in
        guard error == nil else {
          completion()
          return
        }
        refresh(completion: completion)
      }
      store.execute(query)
      store.enableBackgroundDelivery(for: type, frequency: .hourly) { enabled, error in
        if !enabled {
          NSLog("Background health delivery is off: %@", error?.localizedDescription ?? "")
        }
      }
    }
  }

  private static func refresh(completion: @escaping () -> Void) {
    DispatchQueue.main.async {
      guard isConnected, UIApplication.shared.applicationState != .active else {
        completion()
        return
      }
      readToday { readings in
        update(readings: readings, now: Date(), completion: completion)
      }
    }
  }

  static func update(
    readings: [String: Double],
    now: Date,
    center: UNUserNotificationCenter = .current(),
    completion: @escaping () -> Void
  ) {
    center.getPendingNotificationRequests { pending in
      let group = DispatchGroup()
      let extras = extensions(of: pending, now: now)
      for request in extras {
        group.enter()
        center.add(request) { _ in group.leave() }
      }
      for request in pending {
        guard let payload = TrackedReminderPayload(request: request),
          let date = fireDate(of: request),
          Calendar.current.isDate(date, inSameDayAs: now),
          let reading = readings[payload.source]
        else { continue }
        let value = payload.value(reading: reading)
        if !payload.isDaily && payload.isDone(value) {
          center.removePendingNotificationRequests(withIdentifiers: [request.identifier])
          continue
        }
        guard value > 0 else { continue }
        group.enter()
        center.add(refreshed(request, payload: payload, value: value)) { _ in group.leave() }
      }
      group.notify(queue: .main, execute: completion)
    }
  }

  static func refreshed(
    _ request: UNNotificationRequest, payload: TrackedReminderPayload, value: Double
  ) -> UNNotificationRequest {
    let content = mutableContent(of: request)
    let copy = payload.copy(for: value)
    content.title = copy.title
    content.body = copy.body
    return UNNotificationRequest(
      identifier: request.identifier, content: content, trigger: request.trigger)
  }

  static func extensions(of pending: [UNNotificationRequest], now: Date) -> [UNNotificationRequest]
  {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: now)
    guard let horizon = calendar.date(byAdding: .day, value: horizonDays + 1, to: today) else {
      return []
    }
    var usedIds = Set(pending.map(\.identifier))
    var planned = Set(pending.compactMap(slot))
    var nextId = firstExtraId
    var added: [UNNotificationRequest] = []
    let upcoming = pending.sorted {
      (fireDate(of: $0) ?? .distantFuture) < (fireDate(of: $1) ?? .distantFuture)
    }
    for request in upcoming {
      guard pending.count + added.count < maxPending else { break }
      guard let payload = TrackedReminderPayload(request: request), payload.isDaily,
        let date = fireDate(of: request),
        let next = calendar.date(byAdding: .day, value: repeatDays, to: date),
        next < horizon,
        payload.until.map({ dayKey(next) <= $0 }) ?? true,
        planned.insert(slot(payload.habitId, next)).inserted
      else { continue }
      while usedIds.contains(String(nextId)) { nextId += 1 }
      usedIds.insert(String(nextId))

      let fresh = payload.withoutLogged()
      let copy = fresh.copy(for: 0)
      let content = mutableContent(of: request)
      content.title = copy.title
      content.body = copy.body
      content.userInfo[TrackedReminderPayload.userInfoKey] = fresh.raw
      content.userInfo[notificationIdKey] = NSNumber(value: nextId)
      let trigger = UNCalendarNotificationTrigger(
        dateMatching: calendar.dateComponents(
          [.year, .month, .day, .hour, .minute, .second], from: next),
        repeats: false)
      added.append(
        UNNotificationRequest(identifier: String(nextId), content: content, trigger: trigger))
    }
    return added
  }

  static func fireDate(of request: UNNotificationRequest) -> Date? {
    (request.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate()
  }

  private static func slot(_ request: UNNotificationRequest) -> String? {
    guard let payload = TrackedReminderPayload(request: request), payload.isDaily,
      let date = fireDate(of: request)
    else { return nil }
    return slot(payload.habitId, date)
  }

  private static func slot(_ habitId: String, _ date: Date) -> String {
    "\(habitId)|\(dayKey(date))"
  }

  private static func dayKey(_ date: Date) -> String {
    let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
    return String(format: "%d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
  }

  private static func mutableContent(of request: UNNotificationRequest)
    -> UNMutableNotificationContent
  {
    request.content.mutableCopy() as? UNMutableNotificationContent
      ?? UNMutableNotificationContent()
  }

  private static func readToday(completion: @escaping ([String: Double]) -> Void) {
    let now = Date()
    let start = Calendar.current.startOfDay(for: now)
    let group = DispatchGroup()
    var readings: [String: Double] = [:]
    let lock = NSLock()
    func save(_ key: String, _ value: Double?) {
      lock.lock()
      if let value = value { readings[key] = value }
      lock.unlock()
      group.leave()
    }
    group.enter()
    steps(from: start, to: now) { save("steps", $0) }
    group.enter()
    sleepMinutes(
      from: Calendar.current.date(byAdding: .hour, value: -sleepLeadHours, to: start) ?? start,
      to: now
    ) { save("sleep", $0) }
    group.notify(queue: .main) { completion(readings) }
  }

  private static func steps(from: Date, to: Date, completion: @escaping (Double?) -> Void) {
    guard let type = HKObjectType.quantityType(forIdentifier: .stepCount) else {
      completion(nil)
      return
    }
    let query = HKStatisticsQuery(
      quantityType: type,
      quantitySamplePredicate: HKQuery.predicateForSamples(withStart: from, end: to),
      options: .cumulativeSum
    ) { _, statistics, _ in
      completion(statistics?.sumQuantity()?.doubleValue(for: .count()))
    }
    store.execute(query)
  }

  private static func sleepMinutes(from: Date, to: Date, completion: @escaping (Double?) -> Void) {
    guard let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else {
      completion(nil)
      return
    }
    let query = HKSampleQuery(
      sampleType: type,
      predicate: HKQuery.predicateForSamples(withStart: from, end: to),
      limit: HKObjectQueryNoLimit,
      sortDescriptors: nil
    ) { _, samples, _ in
      guard let samples = samples as? [HKCategorySample] else {
        completion(nil)
        return
      }
      completion(sleepMinutes(of: samples))
    }
    store.execute(query)
  }

  private static func sleepMinutes(of samples: [HKCategorySample]) -> Double {
    var staged = 0.0
    var unspecified = 0.0
    for sample in samples {
      let minutes = sample.endDate.timeIntervalSince(sample.startDate) / secondsPerMinute
      if sample.value == HKCategoryValueSleepAnalysis.asleep.rawValue {
        unspecified += minutes
      } else if #available(iOS 16.0, *),
        [
          HKCategoryValueSleepAnalysis.asleepCore.rawValue,
          HKCategoryValueSleepAnalysis.asleepDeep.rawValue,
          HKCategoryValueSleepAnalysis.asleepREM.rawValue,
        ].contains(sample.value)
      {
        staged += minutes
      }
    }
    return staged > 0 ? staged : unspecified
  }
}
