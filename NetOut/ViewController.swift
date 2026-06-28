import UIKit
import WebKit

class ViewController: UIViewController, WKNavigationDelegate, WKUIDelegate {

    var webView: WKWebView!
    var progressBar: UIProgressView!
    var observation: NSKeyValueObservation?

    // MARK: - Ad/Redirect block rules
    // Blocks ad networks, pop-up redirects, trackers commonly used on streaming sites
    let blockRules = """
    [
      { "trigger": { "url-filter": ".*", "resource-type": ["popup"] }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "googlesyndication\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "doubleclick\\\\.net" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "googleadservices\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "adservice\\\\.google\\\\." }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "pagead2\\\\.googlesyndication\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "ads\\\\.youtube\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "pubads\\\\.g\\\\.doubleclick\\\\.net" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "adnxs\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "rubiconproject\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "openx\\\\.net" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "casalemedia\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "criteo\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "outbrain\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "taboola\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "popads\\\\.net" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "popcash\\\\.net" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "propellerads\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "trafficjunky\\\\.net" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "exoclick\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "juicyads\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "revcontent\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "mgid\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "valueclick\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "clickadu\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "adcash\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "hilltopads\\\\.net" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "adsterra\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "bidvertiser\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "infolinks\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "google-analytics\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "googletagmanager\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "facebook\\\\.net\\/en_US\\/fbevents" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "connect\\\\.facebook\\\\.net" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "scorecardresearch\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "quantserve\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "hotjar\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "moatads\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "adsafeprotected\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "amazon-adsystem\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "media\\\\.net" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "sharethrough\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "spotxchange\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "springserve\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "lijit\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "yieldmo\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "sonobi\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "33across\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "smartadserver\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "loopme\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "teads\\\\.tv" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "improvedigital\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "vidazoo\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "undertone\\\\.com" }, "action": { "type": "block" } },
      { "trigger": { "url-filter": "synacor\\\\.com" }, "action": { "type": "block" } }
    ]
    """

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupWebViewWithBlocking()
        setupProgressBar()
    }

    // MARK: - Setup with content blocking
    func setupWebViewWithBlocking() {
        WKContentRuleListStore.default().compileContentRuleList(
            forIdentifier: "NetOutAdBlock",
            encodedContentRuleList: blockRules
        ) { [weak self] ruleList, error in
            guard let self = self else { return }

            let config = WKWebViewConfiguration()
            config.allowsInlineMediaPlayback = true
            config.mediaTypesRequiringUserActionForPlayback = []

            if let ruleList = ruleList {
                config.userContentController.add(ruleList)
            }

            DispatchQueue.main.async {
                self.webView = WKWebView(frame: self.view.bounds, configuration: config)
                self.webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
                self.webView.navigationDelegate = self
                self.webView.uiDelegate = self
                self.webView.allowsBackForwardNavigationGestures = true
                self.webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"
                self.view.insertSubview(self.webView, at: 0)
                self.loadNetOut()
                self.setupProgressObserver()
            }
        }
    }

    func setupProgressBar() {
        progressBar = UIProgressView(progressViewStyle: .bar)
        progressBar.translatesAutoresizingMaskIntoConstraints = false
        progressBar.tintColor = .systemRed
        progressBar.trackTintColor = .clear
        view.addSubview(progressBar)

        NSLayoutConstraint.activate([
            progressBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            progressBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            progressBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            progressBar.heightAnchor.constraint(equalToConstant: 2)
        ])
    }

    func setupProgressObserver() {
        observation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] _, change in
            let progress = Float(change.newValue ?? 0)
            DispatchQueue.main.async {
                self?.progressBar.setProgress(progress, animated: true)
                self?.progressBar.isHidden = progress >= 1.0
            }
        }
    }

    func loadNetOut() {
        let url = URL(string: "https://netout.pages.dev/home")!
        webView.load(URLRequest(url: url))
    }

    // MARK: - Block all new window / popup navigations
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        // Block pop-up windows entirely — this kills redirect tabs
        return nil
    }

    // MARK: - Block external redirect domains
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {

        guard let url = navigationAction.request.url,
              let host = url.host else {
            decisionHandler(.allow)
            return
        }

        // Allow netout and video CDN domains, block everything else that tries to redirect
        let allowedHosts = [
            "netout.pages.dev",
            "pages.dev",
            "tmdb.org",
            "image.tmdb.org",
            "vidsrc",
            "embed",
            "player",
            "vidcloud",
            "vidplay",
            "filemoon",
            "streamtape",
            "doodstream",
            "upstream",
            "mixdrop",
            "mp4upload",
            "fembed",
            "cloudflare",
            "cdnjs",
            "imgur.com",
            "nflxso.net",
            "t.me"
        ]

        let isAllowed = allowedHosts.contains(where: { host.contains($0) })

        // If it's a navigation (user tapped something) and goes off-site → block
        if navigationAction.navigationType == .linkActivated && !isAllowed {
            decisionHandler(.cancel)
            return
        }

        decisionHandler(.allow)
    }

    deinit {
        observation?.invalidate()
    }
}
