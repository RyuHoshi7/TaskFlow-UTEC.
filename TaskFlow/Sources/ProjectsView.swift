import SwiftUI

struct ProjectsView: View {
    @EnvironmentObject var auth: AuthViewModel
    @StateObject private var vm = ProjectViewModel()
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            Group {
                if vm.isLoading { ProgressView("Cargando proyectos…") }
                else if vm.projects.isEmpty {
                    ContentUnavailableView("Sin proyectos", systemImage: "folder",
                        description: Text("Crea tu primer proyecto para comenzar."))
                } else {
                    List {
                        ForEach(vm.projects) { project in
                            NavigationLink {
                                ProjectBoardView(project: project)
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(project.name).font(.headline)
                                    Text(project.description).font(.subheadline).foregroundStyle(.secondary)
                                    Text("\(project.memberIds.count) miembro(s)")
                                        .font(.caption).foregroundStyle(.secondary)
                                }.padding(.vertical, 4)
                            }
                        }.onDelete { offsets in
                            for index in offsets { Task { await vm.deleteProject(vm.projects[index]) } }
                        }
                    }
                }
            }
            .navigationTitle("Mis proyectos")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Salir") { auth.signOut() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAdd) { AddProjectView(vm: vm) }
            .onAppear { vm.startListening() }
            .alert("Error", isPresented: Binding(get: { vm.errorMessage != nil },
                set: { if !$0 { vm.errorMessage = nil } })) {
                    Button("Aceptar", role: .cancel) { vm.errorMessage = nil }
                } message: { Text(vm.errorMessage ?? "") }
        }
    }
}

struct AddProjectView: View {
    @ObservedObject var vm: ProjectViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var description = ""
    var body: some View {
        NavigationStack {
            Form {
                TextField("Nombre del proyecto", text: $name)
                TextField("Descripción", text: $description, axis: .vertical).lineLimit(3...6)
            }.navigationTitle("Nuevo proyecto")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Guardar") {
                            Task { await vm.addProject(name: name, description: description); dismiss() }
                        }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
        }
    }
}