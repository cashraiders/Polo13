import Combine
import SwiftUI
@preconcurrency import WebKit

struct VesperViewportBridge: UIViewRepresentable {
    let url: URL
    let showLab: () -> Void

    func makeUIView(context: Context) -> UIStackView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.allowsAirPlayForMediaPlayback = true
        configuration.allowsPictureInPictureMediaPlayback = true

        let frame = WKWebView(frame: .zero, configuration: configuration)
        frame.navigationDelegate = context.coordinator
        frame.allowsBackForwardNavigationGestures = true
        frame.scrollView.showsHorizontalScrollIndicator = false
        frame.isOpaque = false
        frame.backgroundColor = UIColor(TideglassPalette.background)
        frame.underPageBackgroundColor = frame.backgroundColor

        let refresh = UIRefreshControl()
        refresh.addTarget(context.coordinator, action: #selector(VesperViewportPilot.reloadPage), for: .valueChanged)
        frame.scrollView.refreshControl = refresh

        let toolbar = context.coordinator.makeNavigationToolbar(for: frame)
        let container = UIStackView(arrangedSubviews: [frame, toolbar])
        container.axis = .vertical
        toolbar.heightAnchor.constraint(equalToConstant: 50).isActive = true
        frame.load(URLRequest(url: url))
        return container
    }

    func updateUIView(_ container: UIStackView, context: Context) {}

    func makeCoordinator() -> VesperViewportPilot {
        VesperViewportPilot(homeURL: url, showLab: showLab)
    }
}

final class VesperViewportPilot: NSObject, WKNavigationDelegate {
    private weak var frame: WKWebView?
    private let homeURL: URL
    private let showLab: () -> Void
    private var observers: [AnyCancellable] = []
    private var hasLoadedPage = false
    #if DEBUG
    private var receivedLaunchRedirect = false
    #endif

    init(homeURL: URL, showLab: @escaping () -> Void) {
        self.homeURL = homeURL
        self.showLab = showLab
    }

    func makeNavigationToolbar(for frame: WKWebView) -> UIToolbar {
        self.frame = frame
        let back = navigationButton("Back", symbol: "chevron.backward", action: #selector(goBack))
        let forward = navigationButton("Forward", symbol: "chevron.forward", action: #selector(goForward))
        let reload = navigationButton("Reload", symbol: "arrow.clockwise", action: #selector(reloadPage))
        let home = navigationButton("Home", symbol: "house", action: #selector(goHome))

        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.isUserInteractionEnabled = false
        frame.addSubview(indicator)
        NSLayoutConstraint.activate([
            indicator.centerXAnchor.constraint(equalTo: frame.centerXAnchor),
            indicator.centerYAnchor.constraint(equalTo: frame.centerYAnchor)
        ])

        observers = [
            frame.publisher(for: \.canGoBack).assign(to: \.isEnabled, on: back),
            frame.publisher(for: \.canGoForward).assign(to: \.isEnabled, on: forward),
            frame.publisher(for: \.isLoading).sink { [weak frame] loading in
                if loading {
                    indicator.startAnimating()
                } else {
                    indicator.stopAnimating()
                    frame?.scrollView.refreshControl?.endRefreshing()
                }
            }
        ]

        let appearance = UIToolbarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(TideglassPalette.background)
        let toolbar = UIToolbar()
        toolbar.standardAppearance = appearance
        toolbar.scrollEdgeAppearance = appearance
        toolbar.tintColor = .white
        toolbar.items = [.flexibleSpace(), back, .flexibleSpace(), forward, .flexibleSpace(),
                         reload, .flexibleSpace(), home, .flexibleSpace()]
        return toolbar
    }

    private func navigationButton(_ label: String, symbol: String, action: Selector) -> UIBarButtonItem {
        let item = UIBarButtonItem(image: UIImage(systemName: symbol), style: .plain, target: self, action: action)
        item.accessibilityLabel = label
        return item
    }

    @objc private func goBack() { frame?.goBack() }
    @objc private func goForward() { frame?.goForward() }
    @objc private func goHome() { frame?.load(URLRequest(url: homeURL)) }

    @objc func reloadPage() {
        if frame?.reload() == nil { goHome() }
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url, let scheme = url.scheme?.lowercased() else {
            decisionHandler(.cancel)
            return
        }
        if ["tel", "mailto", "tg", "phonepe", "paytmmp"].contains(scheme) {
            if navigationAction.navigationType == .linkActivated { UIApplication.shared.open(url) }
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        hasLoadedPage = true
        VesperStoreScoreBroker.shared.vesperRequestInAppReviewAfterEligibilityDelay()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        handleFailure(error)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        handleFailure(error)
    }

    private func handleFailure(_ error: Error) {
        if !hasLoadedPage, (error as? URLError)?.code != .cancelled { showLab() }
    }
}
