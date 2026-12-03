# TaskFlow — Proyecto SwiftUI + Firebase

## Integrantes
- Elmer Jose Guzman Alarcon — Carnet: 29-2775-2022
- Jonatha Josue Guzman Alarcon — Carnet: 29-2773-2022

Aplicación iOS académica para gestionar proyectos y tareas en equipo. Implementa autenticación con Firebase Auth, persistencia en Cloud Firestore, listeners en tiempo real y arquitectura MVVM.

## Requisitos
- macOS y Xcode 15 o posterior.
- Cuenta de Firebase y un proyecto Firebase.
- iOS 17 o posterior.

## Configuración
Consulta los pasos de configuración de Firebase y Xcode descritos en el código y la documentación técnica. Se debe agregar `GoogleService-Info.plist` desde el proyecto Firebase propio; no se incluye por ser privado.

## Funciones incluidas
- Registro e inicio de sesión con correo y contraseña.
- Creación y consulta de proyectos propios.
- Creación de tareas con descripción, prioridad y fecha límite.
- Estados: Por hacer, En progreso y Completada.
- Filtro por estado, actualización en tiempo real y eliminación de tareas.

## Alcance
La invitación/gestión de miembros, asignación a otros miembros y edición de proyectos quedan como ampliaciones. El proyecto requiere configuración de Firebase y validación en Xcode antes de ejecutarse.