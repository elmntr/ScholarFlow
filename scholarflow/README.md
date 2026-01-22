# 📚 ScholarFlow

A modern, dark-themed Flutter application for academic task management. ScholarFlow helps students organize their assignments, track deadlines, and stay on top of their academic responsibilities.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)

## ✨ Features

### 📋 Task Management
- **Create Tasks** - Add tasks manually with course code, title, description, deadline, priority, and status
- **Smart Parser** - Paste course announcements and automatically extract task details using AI-powered parsing
- **Quick Status Change** - Long-press any task card to quickly change its status without opening the detail screen
- **Task Filtering** - Filter tasks by status, due date, or course

### 📊 Analytics Dashboard
- **Overall Progress** - Visual circular progress showing completion percentage
- **Priority Breakdown** - See task distribution across urgent, high, medium, and low priorities
- **Course Load** - Visualize workload per course with color-coded bars

### 🔔 Smart Notifications
- **1 Day Before** - Reminder notification the day before deadline
- **2 Hours Before** - Alert when deadline is 2 hours away
- **1 Hour Before** - Urgent notification 1 hour before deadline
- Automatic cancellation when tasks are completed

### 🎨 Modern Dark UI
- Beautiful dark gradient theme with neon accent colors
- Glass-style cards with subtle borders
- Gradient icons and buttons with glow effects
- Haptic feedback for interactions
- Smooth animations and transitions

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0 or higher)
- Dart SDK (3.0 or higher)
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/scholarflow.git
   cd scholarflow
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate database code**
   ```bash
   dart run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Build APK
```bash
# Debug build
flutter build apk --debug

# Release build
flutter build apk --release
```

## 📱 Screenshots

| Dashboard | Task List | Analytics |
|-----------|-----------|-----------|
| Dark gradient header with stats | All tasks with quick status toggle | Progress charts and breakdowns |

| Task Detail | Smart Parser | Status Picker |
|-------------|--------------|---------------|
| Create/edit tasks with reminders | AI-powered task extraction | Long-press to change status |

## 🏗️ Architecture

ScholarFlow follows **Clean Architecture** principles with a clear separation of concerns:

```
lib/
├── core/           # Shared utilities, constants, themes
├── data/           # Database, repositories (data layer)
├── domain/         # Entities, business logic (domain layer)
├── presentation/   # UI screens, widgets, providers (presentation layer)
└── services/       # External services (notifications, parsing)
```

### State Management
- **Riverpod** for reactive state management
- Providers for dependency injection
- StateNotifier for mutable state

### Database
- **Drift (Moor)** for local SQLite database
- Type-safe queries and migrations
- Stream-based reactive data

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` | State management |
| `drift` | SQLite database |
| `flutter_local_notifications` | Push notifications |
| `google_fonts` | Typography (Poppins) |
| `intl` | Date formatting |
| `timezone` | Timezone handling |

## 🎯 Usage

### Creating a Task
1. Tap the **+** button on any screen
2. Choose **Create Manually** or **Smart Parser**
3. Fill in task details or paste announcement text
4. Set reminders and save

### Quick Status Change
1. **Long-press** any task card
2. Select new status from the bottom sheet
3. Status updates immediately

### Viewing Analytics
1. Navigate to the **Analytics** tab
2. View overall progress, priority breakdown, and course load
3. Data updates in real-time as you complete tasks

## 📄 Documentation

See [DOCUMENTATION.md](DOCUMENTATION.md) for a comprehensive guide to all files and their purposes.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Riverpod for elegant state management
- All contributors and testers

---

Made with ❤️ for students everywhere
