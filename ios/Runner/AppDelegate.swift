import Flutter
import HealthKit
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    TrackedReminders.resumeIfConnected()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: InstagramStoriesChannel.name) {
      InstagramStoriesChannel.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: HealthKitChannel.name) {
      HealthKitChannel.register(with: registrar)
    }
  }
}

final class HealthKitChannel {
  static let name = "HealthKitChannel"
  private static let channelName = "floww/health_kit"
  private static let authorizeMethod = "requestAuthorization"
  private static let samplesMethod = "samples"
  private static let dailyRangesMethod = "dailyRanges"
  private static let birthDateMethod = "birthDate"
  private static let store = HKHealthStore()
  private static var pendingAuthorizations: [FlutterResult] = []

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case authorizeMethod:
        requestAuthorization(result: result)
      case birthDateMethod:
        result(birthDate)
      case samplesMethod, dailyRangesMethod:
        guard
          let args = call.arguments as? [String: Any],
          let key = args["type"] as? String,
          let from = args["from"] as? NSNumber,
          let to = args["to"] as? NSNumber
        else {
          result([])
          return
        }
        let start = Date(timeIntervalSince1970: from.doubleValue / 1000)
        let end = Date(timeIntervalSince1970: to.doubleValue / 1000)
        if call.method == samplesMethod {
          samples(key: key, from: start, to: end, result: result)
        } else {
          dailyRanges(key: key, from: start, to: end, result: result)
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static let quantityIdentifiers: [HKQuantityTypeIdentifier] = [
    .stepCount,
    .activeEnergyBurned,
    .heartRate,
    .restingHeartRate,
    .heartRateVariabilitySDNN,
    .oxygenSaturation,
    .respiratoryRate,
    .bodyMass,
    .height,
    .bodyFatPercentage,
    .leanBodyMass,
    .bodyMassIndex,
  ]

  private static var readTypes: Set<HKObjectType> {
    var types = Set<HKObjectType>()
    for identifier in quantityIdentifiers {
      if let type = HKObjectType.quantityType(forIdentifier: identifier) {
        types.insert(type)
      }
    }
    if #available(iOS 16.0, *),
      let wristTemperature = HKObjectType.quantityType(
        forIdentifier: .appleSleepingWristTemperature)
    {
      types.insert(wristTemperature)
    }
    if let sleep = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) {
      types.insert(sleep)
    }
    types.insert(HKObjectType.workoutType())
    if let birthDate = HKObjectType.characteristicType(forIdentifier: .dateOfBirth) {
      types.insert(birthDate)
    }
    for key in ["vo2Max", "heartRateRecovery"] {
      if let type = quantity(for: key)?.type {
        types.insert(type)
      }
    }
    return types
  }

  private static var birthDate: [String: Int]? {
    guard
      HKHealthStore.isHealthDataAvailable(),
      let born = try? store.dateOfBirthComponents(),
      let year = born.year,
      let month = born.month,
      let day = born.day
    else { return nil }
    return ["year": year, "month": month, "day": day]
  }

  private static func quantity(for key: String) -> (type: HKQuantityType, unit: HKUnit)? {
    switch key {
    case "vo2Max":
      guard let type = HKObjectType.quantityType(forIdentifier: .vo2Max) else { return nil }
      let unit = HKUnit.literUnit(with: .milli)
        .unitDivided(by: HKUnit.gramUnit(with: .kilo).unitMultiplied(by: .minute()))
      return (type, unit)
    case "heartRateRecovery":
      if #available(iOS 16.0, *),
        let type = HKObjectType.quantityType(forIdentifier: .heartRateRecoveryOneMinute)
      {
        return (type, HKUnit.count().unitDivided(by: .minute()))
      }
      return nil
    case "heartRate":
      guard let type = HKObjectType.quantityType(forIdentifier: .heartRate) else { return nil }
      return (type, HKUnit.count().unitDivided(by: .minute()))
    default:
      return nil
    }
  }

  private static func requestAuthorization(result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable(), !readTypes.isEmpty else {
      result(false)
      return
    }
    pendingAuthorizations.append(result)
    guard pendingAuthorizations.count == 1 else { return }
    let types = readTypes
    store.getRequestStatusForAuthorization(toShare: [], read: types) { status, _ in
      if status == .unnecessary {
        finishAuthorization(true)
        return
      }
      store.requestAuthorization(toShare: nil, read: types) { success, _ in
        finishAuthorization(success)
      }
    }
  }

  private static func finishAuthorization(_ success: Bool) {
    DispatchQueue.main.async {
      if success { TrackedReminders.start() }
      let waiting = pendingAuthorizations
      pendingAuthorizations = []
      for result in waiting {
        result(success)
      }
    }
  }

  private static func dailyRanges(
    key: String, from: Date, to: Date, result: @escaping FlutterResult
  ) {
    guard HKHealthStore.isHealthDataAvailable(), let quantity = quantity(for: key) else {
      result([])
      return
    }
    let calendar = Calendar.current
    let anchor = calendar.startOfDay(for: from)
    let predicate = HKQuery.predicateForSamples(withStart: anchor, end: to, options: [])
    let query = HKStatisticsCollectionQuery(
      quantityType: quantity.type,
      quantitySamplePredicate: predicate,
      options: [.discreteAverage, .discreteMin, .discreteMax],
      anchorDate: anchor,
      intervalComponents: DateComponents(day: 1)
    )
    query.initialResultsHandler = { _, collection, _ in
      var days: [[String: Any]] = []
      var lastDay: Date?
      collection?.enumerateStatistics(from: anchor, to: to) { statistics, _ in
        guard let average = statistics.averageQuantity() else { return }
        var day: [String: Any] = [
          "value": average.doubleValue(for: quantity.unit),
          "date": milliseconds(statistics.startDate),
        ]
        if let low = statistics.minimumQuantity() {
          day["low"] = low.doubleValue(for: quantity.unit)
        }
        if let high = statistics.maximumQuantity() {
          day["high"] = high.doubleValue(for: quantity.unit)
        }
        days.append(day)
        lastDay = statistics.startDate
      }
      latestSampleDate(of: quantity.type, from: anchor, to: to) { latest in
        if let latest = latest, let lastDay = lastDay, let last = days.indices.last,
          calendar.isDate(latest, inSameDayAs: lastDay)
        {
          days[last]["date"] = milliseconds(latest)
        }
        DispatchQueue.main.async { result(days) }
      }
    }
    store.execute(query)
  }

  private static func latestSampleDate(
    of type: HKQuantityType, from: Date, to: Date, completion: @escaping (Date?) -> Void
  ) {
    let predicate = HKQuery.predicateForSamples(withStart: from, end: to, options: [])
    let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
    let query = HKSampleQuery(
      sampleType: type,
      predicate: predicate,
      limit: 1,
      sortDescriptors: [sort]
    ) { _, samples, _ in
      completion(samples?.first?.endDate)
    }
    store.execute(query)
  }

  private static func milliseconds(_ date: Date) -> Int {
    Int(date.timeIntervalSince1970 * 1000)
  }

  private static func samples(key: String, from: Date, to: Date, result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable(), let quantity = quantity(for: key) else {
      result([])
      return
    }
    let predicate = HKQuery.predicateForSamples(withStart: from, end: to, options: [])
    let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: true)
    let query = HKSampleQuery(
      sampleType: quantity.type,
      predicate: predicate,
      limit: HKObjectQueryNoLimit,
      sortDescriptors: [sort]
    ) { _, samples, _ in
      let values: [[String: Any]] = (samples as? [HKQuantitySample] ?? []).map { sample in
        [
          "value": sample.quantity.doubleValue(for: quantity.unit),
          "date": Int(sample.endDate.timeIntervalSince1970 * 1000),
        ]
      }
      DispatchQueue.main.async { result(values) }
    }
    store.execute(query)
  }
}

final class InstagramStoriesChannel {
  static let name = "InstagramStoriesChannel"
  private static let channelName = "floww/instagram_stories"
  private static let shareMethod = "shareToStory"
  private static let stickerKey = "com.instagram.sharedSticker.stickerImage"
  private static let pasteboardLifetime: TimeInterval = 300

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == shareMethod else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard
        let args = call.arguments as? [String: Any],
        let image = args["image"] as? FlutterStandardTypedData
      else {
        result(false)
        return
      }
      shareToStory(image.data, appId: args["appId"] as? String ?? "", result: result)
    }
  }

  private static func shareToStory(_ image: Data, appId: String, result: @escaping FlutterResult) {
    var components = URLComponents(string: "instagram-stories://share")
    if !appId.isEmpty {
      components?.queryItems = [URLQueryItem(name: "source_application", value: appId)]
    }
    guard let url = components?.url, UIApplication.shared.canOpenURL(url) else {
      result(false)
      return
    }
    UIPasteboard.general.setItems(
      [[stickerKey: image]],
      options: [.expirationDate: Date().addingTimeInterval(pasteboardLifetime)]
    )
    UIApplication.shared.open(url, options: [:]) { opened in
      result(opened)
    }
  }
}
