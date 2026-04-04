import SwiftUI
@available(macOS 26.0, *)
struct TestView: View {
    @State var show = false
    var body: some View {
        if show {
            Button("Test") {}
                .transition(GlassEffectTransition())
        }
    }
}
