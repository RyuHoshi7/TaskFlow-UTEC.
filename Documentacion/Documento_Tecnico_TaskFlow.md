# TaskFlow — Documento técnico

**Estudiante:** Elmer José Guzmán Alarcón  
**Carnet:** 29-2775-2022  
**Integrantes:** Elmer Jose Guzman Alarcon (29-2775-2022) y Jonatha Josue Guzman Alarcon (29-2773-2022)  
**Tecnologías:** SwiftUI, Firebase Authentication, Cloud Firestore y MVVM  
**Fecha:** 03 de diciembre de 2026

## 1. Introducción
TaskFlow es una aplicación móvil para organizar proyectos de equipos pequeños. Permite registrarse, crear proyectos, registrar tareas, definir prioridades y fechas límite y actualizar el avance. Los datos se almacenan en Cloud Firestore y se reflejan mediante escuchas en tiempo real.

## 2. Objetivos
- Organizar actividades dentro de proyectos.
- Implementar autenticación con Firebase Authentication.
- Persistir proyectos y tareas en Cloud Firestore.
- Aplicar MVVM para separar interfaz, estado y acceso a datos.
- Proporcionar validaciones, estados de carga y mensajes de error.

## 3. Arquitectura
- **Model:** AppUser, Project, ProjectTask, TaskPriority y TaskStatus.
- **View:** LoginView, RegisterView, ProjectsView, ProjectBoardView y formularios.
- **ViewModel:** AuthViewModel, ProjectViewModel y TaskViewModel.
- **Servicio:** FirebaseService centraliza autenticación y persistencia.

## 4. Modelo de datos
- **users/{uid}:** name, email, role y createdAt.
- **projects/{projectId}:** name, description, ownerId, memberIds y createdAt.
- **tasks/{taskId}:** title, description, priority, dueDate, status, projectId, assigneeId, createdBy y createdAt.

Las relaciones usan identificadores. Las fechas se guardan como Timestamp; prioridad y estado se representan con cadenas controladas.

## 5. Flujos principales
1. Registro e inicio de sesión con correo y contraseña. Se valida nombre, correo y contraseña mínima de seis caracteres.
2. Creación y consulta de proyectos propios. El propietario inicia como primer miembro.
3. Creación de tareas con descripción, prioridad y fecha límite; se asignan inicialmente al usuario autenticado.
4. El tablero permite filtrar por estado, cambiar estado y eliminar tareas.
5. addSnapshotListener comunica cambios a los ViewModels y actualiza la interfaz.

## 6. Decisiones técnicas
SwiftUI proporciona una interfaz declarativa. Firebase Authentication administra las cuentas. Firestore almacena documentos y sincroniza cambios. MVVM separa responsabilidades y facilita el mantenimiento.

## 7. Seguridad y configuración
Se incluyen reglas iniciales en TaskFlow/Firebase/firestore.rules. Deben revisarse y probarse antes de producción. No se incluye GoogleService-Info.plist porque es privado. Es necesario crear un proyecto Firebase, registrar la app iOS, habilitar Email/Password, crear Firestore y agregar los paquetes FirebaseAuth y FirebaseFirestore en Xcode.

## 8. Pruebas propuestas
- Registro e inicio de sesión válidos e inválidos.
- Creación y consulta de proyectos.
- Creación de tareas, filtros, cambio de estado y eliminación.
- Verificación de actualización en tiempo real.
- Pruebas de reglas de acceso con cuentas de prueba.

**Nota:** estas son pruebas propuestas; el proyecto no se ha compilado ni ejecutado en Xcode en esta entrega.

## 9. Alcance y mejoras
La versión implementa autenticación, proyectos y operaciones principales de tareas. La invitación y gestión de miembros, asignación a otros usuarios y edición avanzada de proyectos quedan como mejoras. Se requiere configurar Firebase y validar la app en Xcode antes de su ejecución.