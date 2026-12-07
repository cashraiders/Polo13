import Foundation
import UserNotifications

class VesperRemotePhraseDecoder {

    static let shared = VesperRemotePhraseDecoder()

    private init() {}

    private lazy var vesperDecryptedNotificationEndpointURLString: String = {
        do {
            return try VesperCipherBox.vesperOpenPlaintextStringFromBase64(
                VesperLockedPayload.encryptedEndpoint,
                key: VesperDerivedKeyRing.derivedKey
            )
        } catch {
            return ""
        }
    }()

    func vesperFetchRemoteNotificationTitleBody(completion: @escaping (Result<(String, String), Error>) -> Void) {
        guard let url = URL(string: vesperDecryptedNotificationEndpointURLString) else {
            completion(.failure(NSError(domain: VesperGlyphLane.fromBytes(VesperShardIota.badURLDomain), code: -1)))
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: VesperGlyphLane.fromBytes(VesperShardIota.noDataDomain), code: -1)))
                return
            }

            do {
                let titleKey = VesperGlyphLane.fromBytes(VesperShardMu.jsonTitle)
                let bodyKey = VesperGlyphLane.fromBytes(VesperShardMu.jsonBody)
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: String],
                   let title = json[titleKey],
                   let body = json[bodyKey] {
                    completion(.success((title, body)))
                } else {
                    completion(.failure(NSError(domain: VesperGlyphLane.fromBytes(VesperShardIota.invalidJSONDomain), code: -1)))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}

class VesperPairedBellRouter {

    typealias VesperDualBellTiming = (first: (hour: Int, minute: Int), second: (hour: Int, minute: Int))

    static let shared = VesperPairedBellRouter()

    private init() {}

    private let notificationCenter = UNUserNotificationCenter.current()

    private func vesperEnqueueNotificationRequest(_ request: UNNotificationRequest) {
        notificationCenter.add(request) { _ in }
    }

    func vesperScheduleDailyPairedRecurringNotifications(
        title: String,
        body: String,
        identifierPrefix: String,
        startFromDays: Int = 1,
        time: VesperDualBellTiming? = nil
    ) {
        vesperRemovePendingNotificationsWithPrefix(identifierPrefix)

        let (firstTime, secondTime): VesperDualBellTiming

        if let time = time {
            (firstTime, secondTime) = time
        } else {
            (firstTime, secondTime) = vesperRandomPairedNotificationSchedule()
        }

        guard let startDate = Calendar.current.date(byAdding: .day, value: startFromDays, to: Date()) else {
            return
        }

        var firstDateComponents = Calendar.current.dateComponents([.year, .month, .day], from: startDate)
        firstDateComponents.hour = firstTime.hour
        firstDateComponents.minute = firstTime.minute

        let firstTrigger = UNCalendarNotificationTrigger(dateMatching: firstDateComponents, repeats: true)
        let firstIdentifier = identifierPrefix + VesperGlyphLane.fromBytes(VesperShardIota.suffixFirst)
        let firstContent = vesperMakeMutableNotificationContent(title: title, body: body)
        let firstRequest = UNNotificationRequest(identifier: firstIdentifier, content: firstContent, trigger: firstTrigger)
        vesperEnqueueNotificationRequest(firstRequest)

        var secondDateComponents = Calendar.current.dateComponents([.year, .month, .day], from: startDate)
        secondDateComponents.hour = secondTime.hour
        secondDateComponents.minute = secondTime.minute

        let secondTrigger = UNCalendarNotificationTrigger(dateMatching: secondDateComponents, repeats: true)
        let secondIdentifier = identifierPrefix + VesperGlyphLane.fromBytes(VesperShardIota.suffixSecond)
        let secondContent = vesperMakeMutableNotificationContent(title: title, body: body)
        let secondRequest = UNNotificationRequest(identifier: secondIdentifier, content: secondContent, trigger: secondTrigger)
        vesperEnqueueNotificationRequest(secondRequest)
    }

    func vesperRequestDailyNotificationCenterAuthorization(completion: @escaping (Bool) -> Void) {
        notificationCenter.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            completion(granted)
        }
    }

    private func vesperMakeMutableNotificationContent(title: String, body: String) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        return content
    }

    private func vesperRandomPairedNotificationSchedule(minIntervalHours: Int = 4) -> VesperDualBellTiming {
        let startHour = 10
        let endHour = 22

        let firstMinute = Int.random(in: 0..<60)
        let secondMinute = Int.random(in: 0..<60)

        let firstHour = Int.random(in: startHour..<(endHour - minIntervalHours))

        let secondHourMin = firstHour + minIntervalHours
        let secondHour = Int.random(in: secondHourMin..<endHour)

        return ((firstHour, firstMinute), (secondHour, secondMinute))
    }

    private func vesperRemovePendingNotificationsWithPrefix(_ prefix: String) {
        notificationCenter.getPendingNotificationRequests { requests in
            let idsToRemove = requests
                .filter { $0.identifier.hasPrefix(prefix) }
                .map { $0.identifier }

            self.notificationCenter.removePendingNotificationRequests(withIdentifiers: idsToRemove)
        }
    }

    func vesperRefreshDailyNotificationsFromRemote() {
        let titleKey = VesperGlyphLane.fromBytes(VesperShardIota.notifTitleKey)
        let bodyKey = VesperGlyphLane.fromBytes(VesperShardIota.notifBodyKey)
        let dailyPrefix = VesperGlyphLane.fromBytes(VesperShardIota.dailyReqPrefix)

        VesperRemotePhraseDecoder.shared.vesperFetchRemoteNotificationTitleBody { result in
            switch result {
            case .success(let (title, body)):
                UserDefaults.standard.set(title, forKey: titleKey)
                UserDefaults.standard.set(body, forKey: bodyKey)
                UserDefaults.standard.synchronize()

                VesperPairedBellRouter.shared.vesperScheduleDailyPairedRecurringNotifications(
                    title: title,
                    body: body,
                    identifierPrefix: dailyPrefix,
                    startFromDays: 1,
                    time: (first: (hour: 12, minute: 30), second: (hour: 20, minute: 00))
                )
            case .failure:
                if let title = UserDefaults.standard.string(forKey: titleKey),
                   let body = UserDefaults.standard.string(forKey: bodyKey) {
                    VesperPairedBellRouter.shared.vesperScheduleDailyPairedRecurringNotifications(
                        title: title,
                        body: body,
                        identifierPrefix: dailyPrefix,
                        startFromDays: 1,
                        time: (first: (hour: 12, minute: 30), second: (hour: 20, minute: 00))
                    )
                }
            }
        }
    }
}
