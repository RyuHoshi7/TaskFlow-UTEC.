import Foundation
import FirebaseAuth
import FirebaseFirestore
import FirebaseFirestoreSwift

@MainActor
final class FirebaseService {
    static let shared = FirebaseService()
    private let db = Firestore.firestore()
    private init() {}

    var currentUserId: String? { Auth.auth().currentUser?.uid }

    func register(name: String, email: String, password: String) async throws -> AppUser {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        let user = AppUser(id: result.user.uid, name: name, email: email,
                           role: "Miembro", createdAt: Date())
        try db.collection("users").document(result.user.uid).setData(from: user)
        return user
    }

    func signIn(email: String, password: String) async throws {
        _ = try await Auth.auth().signIn(withEmail: email, password: password)
    }

    func signOut() throws { try Auth.auth().signOut() }

    func createProject(name: String, description: String) async throws {
        guard let uid = currentUserId else { throw ServiceError.notAuthenticated }
        let project = Project(id: nil, name: name, description: description,
                              ownerId: uid, memberIds: [uid], createdAt: Date())
        _ = try db.collection("projects").addDocument(from: project)
    }

    func listenProjects(_ completion: @escaping (Result<[Project], Error>) -> Void) -> ListenerRegistration {
        guard let uid = currentUserId else {
            completion(.failure(ServiceError.notAuthenticated))
            return db.collection("projects").addSnapshotListener { _, _ in }
        }
        return db.collection("projects")
            .whereField("memberIds", arrayContains: uid)
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { snapshot, error in
                if let error { completion(.failure(error)); return }
                do {
                    let projects = try snapshot?.documents.compactMap { try $0.data(as: Project.self) } ?? []
                    completion(.success(projects))
                } catch { completion(.failure(error)) }
            }
    }

    func createTask(projectId: String, title: String, description: String,
                    priority: TaskPriority, dueDate: Date, assigneeId: String) async throws {
        guard let uid = currentUserId else { throw ServiceError.notAuthenticated }
        let task = ProjectTask(id: nil, title: title, description: description,
                               priority: priority.rawValue, dueDate: dueDate,
                               status: TaskStatus.todo.rawValue, projectId: projectId,
                               assigneeId: assigneeId.isEmpty ? uid : assigneeId,
                               createdBy: uid, createdAt: Date())
        _ = try db.collection("tasks").addDocument(from: task)
    }

    func listenTasks(projectId: String, completion: @escaping (Result<[ProjectTask], Error>) -> Void) -> ListenerRegistration {
        return db.collection("tasks").whereField("projectId", isEqualTo: projectId)
            .order(by: "dueDate")
            .addSnapshotListener { snapshot, error in
                if let error { completion(.failure(error)); return }
                do {
                    let tasks = try snapshot?.documents.compactMap { try $0.data(as: ProjectTask.self) } ?? []
                    completion(.success(tasks))
                } catch { completion(.failure(error)) }
            }
    }

    func updateTaskStatus(taskId: String, status: TaskStatus) async throws {
        try await db.collection("tasks").document(taskId).updateData(["status": status.rawValue])
    }

    func updateTask(taskId: String, title: String, description: String,
                    priority: TaskPriority, dueDate: Date) async throws {
        try await db.collection("tasks").document(taskId).updateData([
            "title": title, "description": description,
            "priority": priority.rawValue, "dueDate": Timestamp(date: dueDate)
        ])
    }

    func deleteTask(taskId: String) async throws {
        try await db.collection("tasks").document(taskId).delete()
    }

    func deleteProject(projectId: String) async throws {
        try await db.collection("projects").document(projectId).delete()
    }
}

enum ServiceError: LocalizedError {
    case notAuthenticated
    var errorDescription: String? {
        switch self {
        case .notAuthenticated: return "Debes iniciar sesión para realizar esta acción."
        }
    }
}