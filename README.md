```md
# Task Manager Flutter Application

A modern, feature-rich task management application built with Flutter, implementing Clean Architecture principles and BLoC state management pattern.

## 📱 Features

### Core Functionality
- ✅ **Task Management**: Create, read, update, and delete tasks
- 🔍 **Advanced Search**: Real-time search with debouncing for optimal performance
- 🎯 **Smart Filtering**: Filter tasks by type (Personal/Work) and completion status
- 📊 **Task Statistics**: Visual dashboard showing total, completed, and pending tasks
- 🔄 **Real-time Updates**: Stream-based architecture for instant UI updates
- 📁 **Bulk Import**: Import tasks from JSON files
- 🗑️ **Bulk Operations**: Delete all tasks with confirmation dialogs

### User Experience
- 🎨 **Modern UI**: Beautiful gradient designs with custom widgets
- 🌊 **Smooth Animations**: Animated transitions and state changes
- 📱 **Responsive Design**: Adaptive layouts for different screen sizes
- 💡 **Smart Empty States**: Helpful empty and error state screens
- 🔔 **Enhanced Notifications**: Custom snackbars for user feedback
- 🎭 **Visual Indicators**: Task type badges, completion status, and "New" labels

### Advanced Features
- 🔤 **Multiple Sort Options**: Sort by creation date or title, ascending/descending
- 🏷️ **Active Filter Chips**: Visual representation of applied filters
- ⏱️ **Debounced Search**: Efficient search implementation to reduce database queries
- 📅 **Date/Time Display**: Formatted timestamps for task tracking
- 🎯 **Filter Combinations**: Apply multiple filters simultaneously

## 🏗️ Architecture

This project follows **Clean Architecture** principles with three distinct layers:

### Project Structure
```
lib/
├── core/
│   ├── error/
│   │   └── failures.dart
│   └── utils/
│       └── debouncer.dart
├── features/
│   └── tasks/
│       ├── data/
│       │   ├── datasources/
│       │   │   └── task_local_datasource.dart
│       │   ├── models/
│       │   │   └── task_model.dart
│       │   └── repositories/
│       │       └── task_repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   │   └── task_entity.dart
│       │   ├── repositories/
│       │   │   └── task_repository.dart
│       │   └── usecases/
│       │       └── get_tasks_stream.dart
│       └── presentation/
│           ├── cubit/
│           │   ├── task_cubit.dart
│           │   └── task_states.dart
│           ├── pages/
│           │   └── tasks_page.dart
│           └── widgets/
│               ├── task_list_item.dart
│               ├── search_bar_widget.dart
│               └── custom_snackbar.dart
└── main.dart
```

### Layer Responsibilities

#### 1. **Domain Layer** (Business Logic)
- `TaskEntity`: Core task model with immutable properties
- `TaskRepository`: Abstract repository interface
- `TaskFilterParams`: Encapsulates filtering parameters
- Use cases for business operations

#### 2. **Data Layer** (Data Management)
- `TaskModel`: Data model with JSON serialization
- `TaskLocalDataSource`: SQLite database operations
- `TaskRepositoryImpl`: Repository implementation with error handling

#### 3. **Presentation Layer** (UI)
- `TaskCubit`: State management with BLoC pattern
- `TaskStates`: Defined states (Initial, Loading, Loaded, Error, Success)
- Widgets: Reusable UI components
- Pages: Screen implementations

## 🎯 Key Design Patterns

### 1. **BLoC Pattern (Cubit)**
State management using `flutter_bloc` for predictable state changes:
```dart
class TaskCubit extends Cubit<TaskState> {
  // Stream-based task watching
  // Debounced search
  // Filter and sort operations
}
```

### 2. **Repository Pattern**
Abstract data access with clean interfaces:
```dart
abstract class TaskRepository {
  Stream<Either<Failure, List<TaskEntity>>> watchTasks({...});
  Future<Either<Failure, void>> addTask(TaskEntity task);
  // ... other operations
}
```

### 3. **Either Type (Functional Error Handling)**
Using `dartz` package for functional error handling:
```dart
Future<Either<Failure, void>> operation() async {
  try {
    // Operation
    return const Right(null);
  } catch (e) {
    return Left(DatabaseFailure('Error message'));
  }
}
```

### 4. **Stream Architecture**
Real-time updates using Dart Streams:
```dart
Stream<List<TaskEntity>> watchTasks() {
  return _database.watchTasks()
    .map((list) => list.map((model) => model.toEntity()).toList());
}
```

### 5. **Debouncing**
Optimized search performance:
```dart
final Debouncer _searchDebouncer = Debouncer(milliseconds: 500);

void searchTasks(String query) {
  _searchDebouncer.run(() {
    // Execute search
  });
}
```

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # State Management
  flutter_bloc: ^8.1.3
  equatable: ^2.0.5
  
  # Database
  sqflite: ^2.3.0
  path: ^1.8.3
  
  # Functional Programming
  dartz: ^0.10.1
  
  # File Handling
  file_picker: ^6.0.0
  
  # Date Formatting
  intl: ^0.18.1
  
  # UI Components
  cupertino_icons: ^1.0.2
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- Android Studio / VS Code
- Android SDK / iOS SDK

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd task_manager_app
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Run the app**
```bash
flutter run
```

### Building for Production

**Android:**
```bash
flutter build apk --release
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

## 💾 Database Schema

### Tasks Table
```sql
CREATE TABLE tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT,
  taskType TEXT NOT NULL,
  isCompleted INTEGER NOT NULL DEFAULT 0,
  createdAt TEXT NOT NULL,
  updatedAt TEXT NOT NULL
)
```

### Indexes
- Index on `taskType` for faster filtering
- Index on `isCompleted` for status queries
- Index on `createdAt` for date sorting

## 🎨 UI Components

### Custom Widgets

#### 1. **TaskListItem**
- Gradient background based on task status
- Type-specific color coding
- Completion indicators
- Delete functionality
- Date/time display

#### 2. **SearchBarWidget**
- Real-time search input
- Filter button integration
- Clear functionality

#### 3. **EnhancedDialog**
- Custom dialog with icon header
- Consistent styling
- Flexible action buttons

#### 4. **CustomSnackBar**
- Success/error variants
- Dismissible notifications
- Icon indicators

### Color Scheme
- **Primary**: Blue (#1976D2)
- **Success**: Green (#4CAF50)
- **Warning**: Orange (#FF9800)
- **Error**: Red (#F44336)
- **Work Tasks**: Orange (#FB8C00)
- **Personal Tasks**: Blue (#1976D2)

## 🔧 Configuration

### JSON Import Format
```json
[
  {
    "title": "Task Title",
    "description": "Task Description",
    "taskType": "Personal",
    "isCompleted": false,
    "createdAt": "2024-01-01T10:00:00.000Z",
    "updatedAt": "2024-01-01T10:00:00.000Z"
  }
]
```

## 📱 Features in Detail

### Task Creation
- Required title field
- Optional description
- Task type selection (Personal/Work)
- Automatic timestamp generation

### Task Editing
- Update all task properties
- Preserves task ID and creation date
- Updates modification timestamp

### Advanced Filtering
- **Type Filter**: Personal, Work, or All
- **Status Filter**: Completed, Pending, or All
- **Search**: Real-time text search
- **Sort**: By date or title, ascending/descending
- **Filter Chips**: Visual feedback for active filters

### Statistics Dashboard
- Total tasks count
- Completed tasks count
- Pending tasks count
- Visual gradient card design

## 🔐 Error Handling

### Failure Types
- `DatabaseFailure`: SQLite operation errors
- `FileFailure`: JSON import errors
- Generic error handling with user-friendly messages

### User Notifications
- Success messages for CRUD operations
- Error dialogs with detailed messages
- Loading indicators during operations
- Confirmation dialogs for destructive actions

## 🎯 Best Practices Implemented

1. **Separation of Concerns**: Clean Architecture layers
2. **Single Responsibility**: Each class has one purpose
3. **Dependency Injection**: Repository pattern
4. **Immutability**: Entity objects with copyWith
5. **Stream Management**: Proper subscription cleanup
6. **Performance**: Debouncing, indexed queries
7. **User Experience**: Loading states, error handling
8. **Code Reusability**: Custom widgets and components

## 🐛 Known Issues & Limitations

- No cloud synchronization
- No task categories beyond Personal/Work
- No recurring tasks support
- No task attachments
- No collaborative features

## 🔮 Future Enhancements

- [ ] Cloud backup and sync
- [ ] Task categories and tags
- [ ] Recurring tasks
- [ ] Task attachments
- [ ] Push notifications
- [ ] Dark mode support
- [ ] Task sharing
- [ ] Priority levels
- [ ] Subtasks
- [ ] Task analytics

```