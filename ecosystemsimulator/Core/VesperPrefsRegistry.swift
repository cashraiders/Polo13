import Foundation

final class VesperPrefsRegistry {
    static let shared = VesperPrefsRegistry()

    private let structKey = VesperGlyphLane.fromBytes(VesperShardLambda.appStructKey)
    private let launchKey = VesperGlyphLane.fromBytes(VesperShardLambda.firstLaunchKey)

    private init() {}

    var text: String {
        get { UserDefaults.standard.string(forKey: structKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: structKey) }
    }

    var isFirstLaunch: Bool {
        get {
            if UserDefaults.standard.object(forKey: launchKey) == nil { return true }
            return UserDefaults.standard.bool(forKey: launchKey)
        }
        set { UserDefaults.standard.set(newValue, forKey: launchKey) }
    }
}
