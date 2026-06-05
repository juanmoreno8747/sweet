import SwiftUI

#if canImport(UIKit)
public struct SweetCandySyrupWebLaunchPanel: View {
    public let configuration: SweetCandySyrupWebConfiguration
    @AppStorage("settings.language") private var preferredLanguage = "en"
    @State private var isLoading = false
    @State private var statusMessage: String?
    @State private var presentedDestination: SweetCandySyrupWebPresentedDestination?

    public init(configuration: SweetCandySyrupWebConfiguration) {
        self.configuration = configuration
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Web Launch Check", systemImage: "camera.viewfinder")
                .font(.headline)
                .foregroundStyle(SweetCandySyrupWebTheme.accent)

            Text("Sends the web launch check and continues with the server-provided destination when available.")
                .font(.subheadline)
                .foregroundStyle(SweetCandySyrupWebTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                Task { await loadDestination() }
            } label: {
                HStack {
                    if isLoading {
                        ProgressView()
                            .tint(SweetCandySyrupWebTheme.navy)
                    }
                    Text(isLoading ? "Checking..." : "Check and open")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(SweetCandySyrupWebTheme.accent)
            .foregroundStyle(SweetCandySyrupWebTheme.navy)
            .disabled(isLoading)

            if let statusMessage {
                Text(statusMessage)
                    .font(.footnote)
                    .foregroundStyle(SweetCandySyrupWebTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(SweetCandySyrupWebTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .fullScreenCover(item: $presentedDestination) { destination in
            NavigationStack {
                SweetCandySyrupWebBrowserScreen(configuration: destination.configuration)
            }
        }
        .sweetCandySyrupWebAudioAware()
    }

    @MainActor
    private func loadDestination() async {
        isLoading = true
        statusMessage = nil
        defer { isLoading = false }

        do {
            let client = SweetCandySyrupWebRequestClient(configuration: configuration)
            let decision = try await client.loadDecision(preferredLanguage: preferredLanguage)

            guard decision.enabled else {
                statusMessage = "Server returned false. Continuing with the local app."
                return
            }

            guard let url = decision.url else {
                statusMessage = "Server returned true but did not include a URL."
                return
            }

            presentedDestination = SweetCandySyrupWebPresentedDestination(
                configuration: configuration.resolvedDestination(url)
            )
        } catch {
            statusMessage = error.localizedDescription
        }
    }
}

public struct SweetCandySyrupWebPresentedDestination: Identifiable {
    public let id = UUID()
    public let configuration: SweetCandySyrupWebConfiguration

    public init(configuration: SweetCandySyrupWebConfiguration) {
        self.configuration = configuration
    }
}
#endif
