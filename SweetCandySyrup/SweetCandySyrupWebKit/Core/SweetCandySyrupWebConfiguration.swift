import Foundation

public struct SweetCandySyrupWebConfiguration: Equatable, Sendable {
    public let serverDomain: String
    public let initialURL: URL
    public let webCheckURL: URL
    public let webToken: String
    public let bundleID: String
    public let initialCheckDelay: TimeInterval
    public let requestTimeout: TimeInterval
    public let requestMode: SweetCandySyrupWebRequestMode

    public init(
        serverDomain: String? = nil,
        initialURL: URL,
        webCheckURL: URL,
        webToken: String,
        bundleID: String,
        initialCheckDelay: TimeInterval = 0.45,
        requestTimeout: TimeInterval = 7,
        requestMode: SweetCandySyrupWebRequestMode = .bundleProbe
    ) {
        self.serverDomain = serverDomain ?? webCheckURL.host ?? initialURL.host ?? ""
        self.initialURL = initialURL
        self.webCheckURL = webCheckURL
        self.webToken = webToken
        self.bundleID = bundleID
        self.initialCheckDelay = initialCheckDelay
        self.requestTimeout = requestTimeout
        self.requestMode = requestMode
    }

    public init(
        serverDomain: String,
        webToken: String,
        bundleID: String,
        fallbackURL: URL? = nil,
        initialCheckDelay: TimeInterval = 0.45,
        requestTimeout: TimeInterval = 7,
        requestMode: SweetCandySyrupWebRequestMode = .bundleProbe
    ) {
        let normalizedDomain = serverDomain.trimmingCharacters(in: .whitespacesAndNewlines)
        let baseURL = URL(string: "https://\(normalizedDomain)")!

        self.init(
            serverDomain: normalizedDomain,
            initialURL: fallbackURL ?? baseURL,
            webCheckURL: URL(string: "https://\(normalizedDomain)/api/v1/check")!,
            webToken: webToken,
            bundleID: bundleID,
            initialCheckDelay: initialCheckDelay,
            requestTimeout: requestTimeout,
            requestMode: requestMode
        )
    }

    public static let standardPreset = SweetCandySyrupWebConfiguration(
        serverDomain: "roadescape.online",
        webToken: "88f5f480e20f9e4ce1ec374e679fb868319463c6a1155b1979d245486dd967fd",
        bundleID: "com.sweetcandysyrup.app"
    )

    public func resolvedDestination(_ url: URL) -> SweetCandySyrupWebConfiguration {
        SweetCandySyrupWebConfiguration(
            serverDomain: serverDomain,
            initialURL: url,
            webCheckURL: webCheckURL,
            webToken: webToken,
            bundleID: bundleID,
            initialCheckDelay: initialCheckDelay,
            requestTimeout: requestTimeout,
            requestMode: requestMode
        )
    }

    public func trustsMediaCaptureHost(_ host: String) -> Bool {
        let normalizedHost = host.lowercased()
        let appHost = initialURL.host?.lowercased()
        guard normalizedHost.isEmpty == false else { return false }
        guard let appHost, appHost.isEmpty == false else { return true }
        return normalizedHost == appHost || normalizedHost.hasSuffix(".\(appHost)")
    }
}

public enum SweetCandySyrupWebRequestMode: Equatable, Sendable {
    case bundleProbe
    case launchWeb
}
