import Foundation
import Combine
import FirebaseFirestore

@MainActor
final class ProjectViewModel: ObservableObject {
    @Published var projects: [Project] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    private var listener: ListenerRegistration?

    func startListening() {
        listener?.remove()
        isLoading = true
        listener = FirebaseService.shared.listenProjects { [weak self] result in
            Task { @MainActor in
                self?.isLoading = false
                switch result {
                case .success(let projects): self?.projects = projects
                case .failure(let error): self?.errorMessage = error.localizedDescription
                }
            }
        }
    }

    func addProject(name: String, description: String) async {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "El nombre del proyecto es obligatorio."; return
        }
        do { try await FirebaseService.shared.createProject(name: name, description: description) }
        catch { errorMessage = error.localizedDescription }
    }

    func deleteProject(_ project: Project) async {
        guard let id = project.id else { return }
        do { try await FirebaseService.shared.deleteProject(projectId: id) }
        catch { errorMessage = error.localizedDescription }
    }

    deinit { listener?.remove() }
}