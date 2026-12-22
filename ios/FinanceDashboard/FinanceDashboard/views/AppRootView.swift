import SwiftUI

struct AppRootView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel

    var body: some View {
        Group {
            if authViewModel.isCheckingSession {
                ProgressView("Checking your session...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if authViewModel.session != nil {
                HomeView()
            } else {
                SignInView()
            }
        }
        .task {
            await authViewModel.observeSession()
        }
    }
}
