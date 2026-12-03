import SwiftUI

struct ProjectBoardView: View {
    let project: Project
    @StateObject private var vm = TaskViewModel()
    @State private var showAdd = false
    @State private var filter: TaskStatus?

    private var filteredTasks: [ProjectTask] {
        guard let filter else { return vm.tasks }
        return vm.tasks.filter { $0.taskStatus == filter }
    }

    var body: some View {
        VStack {
            Picker("Estado", selection: $filter) {
                Text("Todas").tag(TaskStatus?.none)
                ForEach(TaskStatus.allCases) { status in
                    Text(status.rawValue).tag(TaskStatus?.some(status))
                }
            }.pickerStyle(.segmented).padding(.horizontal)
            if vm.isLoading { ProgressView("Cargando tareas…") }
            else if filteredTasks.isEmpty {
                ContentUnavailableView("No hay tareas", systemImage: "checklist",
                    description: Text("Agrega una tarea o cambia el filtro."))
            } else {
                List {
                    ForEach(filteredTasks) { task in
                        TaskRow(task: task) { status in
                            Task { await vm.changeStatus(task, to: status) }
                        }
                        .swipeActions {
                            Button(role: .destructive) { Task { await vm.remove(task) } } label: {
                                Label("Eliminar", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(project.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showAdd = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showAdd) { AddTaskView(project: project, vm: vm) }
        .onAppear { if let id = project.id { vm.startListening(projectId: id) } }
        .alert("Error", isPresented: Binding(get: { vm.errorMessage != nil },
            set: { if !$0 { vm.errorMessage = nil } })) {
                Button("Aceptar", role: .cancel) { vm.errorMessage = nil }
            } message: { Text(vm.errorMessage ?? "") }
    }
}

struct TaskRow: View {
    let task: ProjectTask
    let onStatusChange: (TaskStatus) -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(task.title).font(.headline)
                Spacer()
                Text(task.priority).font(.caption.bold()).padding(6)
                    .background(task.taskPriority == .high ? .red.opacity(0.15) : .blue.opacity(0.12))
                    .clipShape(Capsule())
            }
            if !task.description.isEmpty {
                Text(task.description).font(.subheadline).foregroundStyle(.secondary)
            }
            HStack {
                Label(task.dueDate.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                Spacer()
                Menu {
                    ForEach(TaskStatus.allCases) { status in
                        Button(status.rawValue) { onStatusChange(status) }
                    }
                } label: {
                    Text(task.status).font(.caption).padding(6)
                        .background(.gray.opacity(0.15)).clipShape(Capsule())
                }
            }.font(.caption)
        }.padding(.vertical, 5)
    }
}

struct AddTaskView: View {
    let project: Project
    @ObservedObject var vm: TaskViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var description = ""
    @State private var priority: TaskPriority = .medium
    @State private var dueDate = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()

    var body: some View {
        NavigationStack {
            Form {
                Section("Información") {
                    TextField("Título", text: $title)
                    TextField("Descripción", text: $description, axis: .vertical).lineLimit(2...5)
                }
                Section("Planificación") {
                    Picker("Prioridad", selection: $priority) {
                        ForEach(TaskPriority.allCases) { Text($0.rawValue).tag($0) }
                    }
                    DatePicker("Fecha límite", selection: $dueDate, displayedComponents: .date)
                }
            }.navigationTitle("Nueva tarea")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Guardar") {
                            guard let projectId = project.id else { return }
                            Task {
                                await vm.addTask(projectId: projectId, title: title,
                                    description: description, priority: priority, dueDate: dueDate)
                                dismiss()
                            }
                        }.disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
        }
    }
}