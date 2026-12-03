import Foundation
import Combine
import FirebaseAuth

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var user: User? = Auth.auth().currentUser
    @Published var isLoading = false
    @Published var errorMessage: String?
    private var authListener: AuthStateDidChangeListenerHandle?

    init() {
        authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            self?.user = user
        }
    }

    deinit {
        if let authListener { Auth.auth().removeStateDidChangeListener(authListener) }
    }

    func signIn(email: String, password: String) async {
        guard !email.trimmingCharacters(in: .whitespaces).isEmpty, password.count >= 6 else {
            errorMessage = "Ingresa un correo y una contraseña de al menos 6 caracteres."
            return
        }
        isLoading = true
        defer { isLoading = false }
        do { try await FirebaseService.shared.signIn(email: email, password: password) }
        catch { errorMessage = error.localizedDescription }
    }

    func register(name: String, email: String, password: String) async {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty,
              email.contains("@"), password.count >= 6 else {
            errorMessage = "Completa el nombre, usa un correo válido y una contraseña de 6 caracteres o más."
            return
        }
        isLoading = true
        defer { isLoading = false }
        do { _ = try await FirebaseService.shared.register(name: name, email: email, password: password) }
        catch { errorMessage = error.localizedDescription }
    }

    func signOut() {
        do { try FirebaseService.shared.signOut() }
        catch { errorMessage = error.localizedDescription }
    }
}