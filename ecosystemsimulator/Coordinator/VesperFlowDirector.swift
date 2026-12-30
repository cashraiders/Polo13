import Combine
import Foundation
import Network

enum VesperLaneState: Equatable {
    case vesperLocalLane
    case vesperExternalLane(URL)
    case vesperWarmupLane
}

@MainActor
final class VesperFlowDirector: ObservableObject {
    @Published private(set) var activeSurface: VesperLaneState = .vesperWarmupLane
    @Published private(set) var isNetworkUnavailable = false
    
    private let monitor = NWPathMonitor()
    
#if DEBUG
    private static let simulateRedirect = true
#endif
    
    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let offline = path.status == .unsatisfied
            DispatchQueue.main.async {
                self?.isNetworkUnavailable = offline
            }
        }
        monitor.start(queue: DispatchQueue(label: "Tideglass.network"))
    }
    
    func resolveLaunch() async {
        guard activeSurface == .vesperWarmupLane else { return }
        let server = await TideglassBackendConfiguration.resolveAppServer()
        var url: URL?
        if let server {
            do {
                url = try await TideglassLinkAPI.fetch(at: server)
            } catch {
            }
        } else {
        }
        
        guard !Task.isCancelled, activeSurface == .vesperWarmupLane else { return }
        if !isNetworkUnavailable, let finalURL = launchDestination(for: url) {
            activeSurface = .vesperExternalLane(finalURL)
        } else {
            showLab()
        }
        VesperPrefsRegistry.shared.isFirstLaunch = false
    }
    
    private func launchDestination(for url: URL?) -> URL? {
        return url == TideglassPrivacy.externalURL ? url : nil
    }
    
    func showLab() {
        activeSurface = .vesperLocalLane
    }
    
    deinit {
        monitor.cancel()
    }
}
