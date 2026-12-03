import SwiftUI

struct RootView: View {
    @EnvironmentObject var auth: AuthViewModel
    var body: some View {
        Group {
            if auth.user == nil { LoginView() }
            else { ProjectsView() }
        }
        .alert("Aviso", isPresented: Binding(
            get: { auth.errorMessage != nil },
            set: { if !$0 { auth.errorMessage = nil } }
        )) { Button("Aceptar", role: .cancel) { auth.errorMessage = nil } }
        message: { Text(auth.errorMessage ?? "") }
    }
}