import Foundation
import Combine
import FirebaseFirestore

@MainActor
final class TaskViewModel: ObservableObject {
    @Published var tasks: [ProjectTask] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    private var listener: ListenerRegistration?

    func startListening(projectId: String) {
        listener?.remove()
        isLoading = true
        listener = FirebaseService.shared.listenTasks(projectId: projectId) { [weak self] result in
            Task { @MainActor in
                self?.isLoading = false
                switch result {
                case .success(let tasks): self?.tasks = tasks
                case .failure(let error): self?.errorMessage = error.localizedDescription
                }
            }
        }
    }

    func addTask(projectId: String, title: String, description: String,
                 priority: TaskPriority, dueDate: Date) async {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "El título de la tarea es obligatorio."; return
        }
        do {
            try await FirebaseService.shared.createTask(projectId: projectId, title: title,
                description: description, priority: priority, dueDate: dueDate,
                assigneeId: FirebaseService.shared.currentUserId ?? "")
        } catch { errorMessage = error.localizedDescription }
    }

    func changeStatus(_ task: ProjectTask, to status: TaskStatus) async {
        guard let id = task.id else { return }
        do { try await FirebaseService.shared.updateTaskStatus(taskId: id, status: status) }
        catch { errorMessage = error.localizedDescription }
    }

    func remove(_ task: ProjectTask) async {
        guard let id = task.id else { return }
        do { try await FirebaseService.shared.deleteTask(taskId: id) }
        catch { errorMessage = error.localizedDescription }
    }

    deinit { listener?.remove() }
}