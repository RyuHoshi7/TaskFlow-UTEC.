import Foundation
import FirebaseFirestore
import FirebaseFirestoreSwift

enum TaskPriority: String, CaseIterable, Codable, Identifiable {
    case low = "Baja"
    case medium = "Media"
    case high = "Alta"
    var id: String { rawValue }
}

enum TaskStatus: String, CaseIterable, Codable, Identifiable {
    case todo = "Por hacer"
    case inProgress = "En progreso"
    case completed = "Completada"
    var id: String { rawValue }
}

struct AppUser: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var email: String
    var role: String
    var createdAt: Date
}

struct Project: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var description: String
    var ownerId: String
    var memberIds: [String]
    var createdAt: Date
}

struct ProjectTask: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var description: String
    var priority: String
    var dueDate: Date
    var status: String
    var projectId: String
    var assigneeId: String
    var createdBy: String
    var createdAt: Date

    var taskPriority: TaskPriority { TaskPriority(rawValue: priority) ?? .medium }
    var taskStatus: TaskStatus { TaskStatus(rawValue: status) ?? .todo }
}