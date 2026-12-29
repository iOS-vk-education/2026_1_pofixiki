import SwiftUI

struct SignOutButton: View {
    @Environment(\.services) private var services
    @Environment(AppSession.self) private var session
    @State private var isSigningOut = false
    @State private var errorText: String?

    var body: some View {
        Button("Выйти") {
            Task {
                isSigningOut = true
                defer { isSigningOut = false }
                do {
                    try await services.auth.signOut()
                    session.stage = .signedOut
                } catch {
                    errorText = error.localizedDescription
                }
            }
        }
        .disabled(isSigningOut)
        .alert("Не удалось выйти", isPresented: Binding(
            get: { errorText != nil },
            set: { if !$0 { errorText = nil } }
        )) {
            Button("ОК") {}
        } message: {
            Text(errorText ?? "")
        }
    }
}
