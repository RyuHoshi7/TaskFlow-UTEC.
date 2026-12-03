import SwiftUI

struct LoginView: View {
    @EnvironmentObject var auth: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showRegister = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Image(systemName: "checkmark.square.fill").font(.system(size: 54)).foregroundStyle(.blue)
                Text("TaskFlow").font(.largeTitle.bold())
                Text("Organiza el trabajo en equipo").foregroundStyle(.secondary)
                TextField("Correo electrónico", text: $email).textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress).textFieldStyle(.roundedBorder)
                SecureField("Contraseña", text: $password).textFieldStyle(.roundedBorder)
                Button { Task { await auth.signIn(email: email, password: password) } } label: {
                    if auth.isLoading { ProgressView().frame(maxWidth: .infinity) }
                    else { Text("Iniciar sesión").frame(maxWidth: .infinity) }
                }.buttonStyle(.borderedProminent).disabled(auth.isLoading)
                Button("Crear una cuenta") { showRegister = true }
            }.padding()
            .sheet(isPresented: $showRegister) { RegisterView() }
        }
    }
}

struct RegisterView: View {
    @EnvironmentObject var auth: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Datos de la cuenta") {
                    TextField("Nombre", text: $name)
                    TextField("Correo electrónico", text: $email).textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                    SecureField("Contraseña (mínimo 6 caracteres)", text: $password)
                }
                Button {
                    Task {
                        await auth.register(name: name, email: email, password: password)
                        if auth.user != nil { dismiss() }
                    }
                } label: {
                    if auth.isLoading { ProgressView() } else { Text("Registrarme") }
                }.disabled(auth.isLoading)
            }.navigationTitle("Registro")
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Cerrar") { dismiss() } } }
        }
    }
}