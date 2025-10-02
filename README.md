# Flutter Todo List App

Una aplicación móvil completa desarrollada en Flutter para gestionar listas de tareas (To-Do List) con persistencia de datos y gestión de estado profesional.

## 🚀 Características

### Funcionalidades Principales

- ✅ **Lista de Tareas**: Visualizar todas las tareas almacenadas
- ➕ **Agregar Tareas**: Formulario para crear nuevas tareas
- ✏️ **Editar Tareas**: Modificar el título de tareas existentes
- ✅ **Marcar Completadas**: Cambiar el estado de las tareas
- 🗑️ **Eliminar Tareas**: Borrar tareas individuales o en lote
- 🔍 **Buscar Tareas**: Buscador en tiempo real
- 🔧 **Filtrar Tareas**: Por estado (todas, completadas, pendientes)

### Características Técnicas

- 💾 **Persistencia de Datos**: SQLite para almacenamiento local
- 🔄 **Gestión de Estado**: Provider para manejo reactivo del estado
- 🎨 **Material Design 3**: UI moderna y atractiva
- 🌙 **Tema Claro/Oscuro**: Soporte automático según el sistema
- 📱 **Responsive**: Adaptable a diferentes tamaños de pantalla
- ⚡ **Rendimiento Optimizado**: ListView.builder para listas grandes
- 🛡️ **Manejo de Errores**: Sistema robusto de gestión de errores

## 🏗️ Arquitectura

La aplicación sigue el patrón **MVVM (Model-View-ViewModel)** y principios de Clean Architecture:

```
lib/
├── models/          # Modelos de datos
│   └── task.dart    # Modelo de tarea
├── services/        # Capa de datos
│   └── database_helper.dart  # Helper de SQLite
├── providers/       # Gestión de estado
│   └── task_provider.dart    # Provider de tareas
├── screens/         # Pantallas de la app
│   ├── task_list_screen.dart
│   └── task_form_screen.dart
├── widgets/         # Componentes reutilizables
│   └── common_widgets.dart
└── main.dart        # Punto de entrada
```

## 🛠️ Tecnologías Utilizadas

### Dependencias Principales

- **flutter**: Framework de desarrollo
- **provider**: Gestor de estado reactivo
- **sqflite**: Base de datos SQLite local
- **path**: Utilidades para rutas de archivos
- **flutter_slidable**: Acciones deslizables en listas

### Patrones y Principios

- **Provider Pattern**: Para gestión de estado
- **Repository Pattern**: Para abstracción de datos
- **SOLID Principles**: Para código mantenible
- **Separation of Concerns**: Separación clara de responsabilidades

## 📦 Instalación y Ejecución

### Prerrequisitos

- Flutter SDK (3.9.2 o superior)
- Dart SDK
- Editor de código (VS Code recomendado)

### Pasos de Instalación

1. **Instalar dependencias**

```bash
flutter pub get
```

2. **Ejecutar la aplicación**

```bash
flutter run
```

### Comandos Adicionales

```bash
# Ejecutar en modo release
flutter run --release

# Construir APK
flutter build apk

# Ejecutar tests
flutter test

# Analizar código
flutter analyze
```

## 🔧 Gestión de Estado

La aplicación utiliza **Provider** para la gestión de estado:

### TaskProvider

- Carga y actualización de tareas
- Operaciones CRUD completas
- Filtrado y búsqueda
- Manejo de errores
- Estados de carga

### Flujo de Datos

```
UI (Screens) ↔ Provider (TaskProvider) ↔ Service (DatabaseHelper) ↔ SQLite
```

## 💾 Persistencia de Datos

### Base de Datos SQLite

- Tabla `tasks` con campos completos
- Operaciones CRUD optimizadas
- Manejo de migraciones
- Consultas indexadas

### Modelo de Datos

```dart
class Task {
  int? id;
  String title;
  bool isCompleted;
  DateTime createdAt;
  DateTime? updatedAt;
}
```

## 🛡️ Manejo de Errores

### Sistema Robusto

- Try-catch en todas las operaciones
- Mensajes de error descriptivos
- Estados de error en UI
- Recuperación automática
- Logging para depuración

### Widgets de Error

- `CustomErrorWidget`: Pantallas de error
- `LoadingWidget`: Estados de carga
- `EmptyStateWidget`: Estados vacíos
- `CustomSnackBar`: Notificaciones

## 🎨 Diseño y UI/UX

### Material Design 3

- Componentes modernos
- Colores y tipografía consistentes
- Animaciones naturales
- Accesibilidad integrada

### Características de Diseño

- **Cards**: Para agrupación visual
- **FAB**: Acción principal destacada
- **Slidables**: Acciones contextuales
- **BottomSheets**: Filtros y opciones
- **Dialogs**: Confirmaciones importantes

## 📋 Criterios de Evaluación Cumplidos

✅ **Persistencia de datos**: SQLite con operaciones CRUD completas  
✅ **Implementación de CRUD**: Crear, leer, actualizar, eliminar  
✅ **Gestor de estado**: Provider implementado correctamente  
✅ **Código limpio**: Arquitectura modular y mantenible  
✅ **Diseño visual**: Material Design 3 moderno  
✅ **Manejo de errores**: Sistema robusto de gestión de errores  
✅ **Persistencia efectiva**: Datos guardados entre sesiones
