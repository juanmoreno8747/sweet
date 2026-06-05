import SwiftUI

#if canImport(UIKit)
import UIKit

private struct SweetCandySyrupWebAudioModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .onAppear {
                SweetCandySyrupWebRuntime.activateGameAudio()
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                SweetCandySyrupWebRuntime.activateGameAudio()
            }
    }
}

extension View {
    func sweetCandySyrupWebAudioAware() -> some View {
        modifier(SweetCandySyrupWebAudioModifier())
    }
}
#endif
