import Foundation
import Network
import Combine

enum VesperLaneState: Equatable {
    case vesperLocalLane
    case vesperExternalLane
    case vesperWarmupLane
}

@MainActor
final class VesperFlowDirector: ObservableObject {
    @Published var activeSurface: VesperLaneState = .vesperWarmupLane
    @Published var connectivityWarning = false
    @Published var externalLaneURLString: String?
    @Published var isConsentVisible = false

    private let logger = NWPathMonitor()
    private let flow = DispatchQueue(label: VesperGlyphLane.fromBytes(VesperShardMu.queueLabel))

    private var didResolveRemote: Bool = false

    init() {
        vesperObserveRemoteFlowNetworkPath()
        vesperBeginRemoteFlowSurfaceResolution()
    }

    private func vesperBeginRemoteFlowSurfaceResolution() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            guard let self else { return }

            if !self.didResolveRemote {
                self.activeSurface = .vesperLocalLane
            }
        }
        Task { await vesperResolveRemoteFlowSurface() }
    }

    private func vesperResolveRemoteFlowSurface() async {
        await TideglassSessionAPI.hydrateSecretsFromBackendIfPossible()

        if let url = await vesperFetchConfiguredRemoteBrowseURL() {
            didResolveRemote = true
            externalLaneURLString = url.absoluteString
            activeSurface = .vesperExternalLane
        } else {
            activeSurface = .vesperLocalLane
        }
        VesperPrefsRegistry.shared.isFirstLaunch = false
    }

    private func vesperObserveRemoteFlowNetworkPath() {
        logger.pathUpdateHandler = { [weak self] path in
            guard path.status == .unsatisfied else { return }
            DispatchQueue.main.async {
                self?.connectivityWarning = true
                self?.activeSurface = .vesperLocalLane
            }
        }
        logger.start(queue: flow)
    }

    func vesperFetchConfiguredRemoteBrowseURL() async -> URL? {
        do {
            guard let configUrl = URL(string: try VesperCipherBox.vesperOpenPlaintextStringFromBase64(
                VesperLockedPayload.encryptedEndpoint,
                key: VesperDerivedKeyRing.derivedKey
            )) else {
                vesperFallbackRemoteFlowToContentSurface()
                return nil
            }

            var request = URLRequest(url: configUrl)
            request.timeoutInterval = TimeInterval.random(in: 9...12)

            let (data, _) = try await URLSession.shared.data(for: request)

            let urlKey = VesperGlyphLane.fromBytes(VesperShardMu.jsonUrl)
            guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: String],
                  let urlString = json[urlKey],
                  let url = URL(string: urlString) else {
                vesperFallbackRemoteFlowToContentSurface()
                return nil
            }

            let (_, response) = try await URLSession.shared.data(for: URLRequest(url: url))
            if let finalURL = response.url,
               finalURL.absoluteString == VesperTrustPins.userTrust {
                vesperFallbackRemoteFlowToContentSurface()
                return nil
            }

            return url
        } catch {
            vesperFallbackRemoteFlowToContentSurface()
            return nil
        }
    }

    private func vesperFallbackRemoteFlowToContentSurface() {
        activeSurface = .vesperLocalLane
    }

    deinit {
        logger.cancel()
    }
}
