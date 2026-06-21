import SwiftUI

@main
struct MyApp: App {
    @StateObject private var viewModel = AppViewModel()
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(viewModel)
                .onAppear {
                    AudioManager.shared.configureLoopTrim(startOffset: 0.03,
                                                        endOffset: 0.85)
                }
        }
    }
}
