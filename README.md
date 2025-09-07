# WillingHost BNB Management System - Frontend

A comprehensive Flutter-based frontend application for the WillingHost BNB (Bed & Breakfast) management system. This app provides a beautiful, user-friendly interface for both guests and hosts to manage their BNB experiences.

## 🌟 Features

### For Guests
- **User Authentication** - Secure login and registration
- **BNB Search & Discovery** - Advanced search with filters
- **Property Viewing** - Detailed property information with image galleries
- **Booking Management** - Book properties and manage reservations
- **Profile Management** - Update personal information and preferences
- **Bills & Payments** - View and manage booking payments
- **Reviews & Ratings** - Leave reviews for properties

### For Hosts
- **Property Management** - Add, edit, and manage BNB listings
- **Booking Oversight** - Monitor and manage guest bookings
- **Revenue Tracking** - View earnings and financial reports
- **Guest Communication** - Respond to guest inquiries
- **Property Analytics** - Track property performance metrics

### Universal Features
- **Responsive Design** - Works seamlessly on web and mobile
- **Offline Support** - Basic functionality available offline
- **Real-time Notifications** - Stay updated with booking changes
- **Multi-language Support** - Localized for global users
- **Dark/Light Theme** - User preference-based theming

## 🎨 Design System

The app follows the **WillingHost Design Language** with:
- **Purple-Pink Gradient** primary color scheme
- **Modern, Clean UI** with rounded corners and smooth animations
- **Consistent Typography** using system fonts
- **Accessible Design** following WCAG guidelines
- **Mobile-First Approach** with responsive breakpoints

## 🏗️ Architecture

### Clean Architecture Principles
```
lib/
├── core/                 # Core functionality and utilities
│   ├── navigation/       # App routing and navigation
│   ├── theme/           # Design system and theming
│   ├── utils/           # Utilities, constants, helpers
│   └── widgets/         # Core reusable widgets
├── features/            # Feature-based modules
│   ├── auth/           # Authentication feature
│   ├── bnb/            # BNB management feature
│   ├── profile/        # User profile feature
│   ├── search/         # Search and filtering
│   └── ...             # Other features
├── shared/             # Shared components
│   └── widgets/        # Common UI widgets
└── main.dart          # App entry point
```

### Key Technologies
- **Flutter** - Cross-platform framework
- **Provider** - State management
- **GoRouter** - Navigation and routing
- **Dio** - HTTP client for API calls
- **SharedPreferences** - Local data storage
- **JSON Serializable** - Model serialization

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (2.18.0 or higher)
- Android Studio / VS Code
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-repo/bnb-frontend.git
   cd bnb-frontend
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate model files**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Configure environment**
   - Create `lib/core/config/app_config.dart`
   - Set your API base URL and other configurations

5. **Run the app**
   ```bash
   # For development
   flutter run
   
   # For web
   flutter run -d web
   
   # For Android APK
   flutter build apk --release
   ```

### Environment Setup

Create a `.env` file in the root directory:
```env
API_BASE_URL=https://your-api-url.com/api
CLOUDINARY_CLOUD_NAME=your-cloudinary-name
GOOGLE_MAPS_API_KEY=your-google-maps-key
```

## 📱 Supported Platforms

- **Web** - Progressive Web App (PWA) ready
- **Android** - Native Android app
- **iOS** - Native iOS app (with minor adjustments)

## 🧪 Testing

### Running Tests

```bash
# Unit tests
flutter test

# Widget tests
flutter test test/widget_test.dart

# Integration tests
flutter test integration_test/
```

### Test Coverage

The app includes comprehensive testing:
- **Unit Tests** - Service layer and business logic
- **Widget Tests** - UI components and user interactions
- **Integration Tests** - End-to-end user flows
- **Golden Tests** - Visual regression testing

## 📖 API Integration

The app integrates with a Laravel-based backend API:

### Authentication Endpoints
- `POST /auth/login` - User login
- `POST /auth/register` - User registration
- `GET /auth/me` - Get current user
- `POST /auth/logout` - User logout

### BNB Management Endpoints
- `GET /bnbs` - List all BNBs
- `POST /bnbs` - Create new BNB
- `GET /bnbs/{id}` - Get specific BNB
- `PUT /bnbs/{id}` - Update BNB
- `DELETE /bnbs/{id}` - Delete BNB

### Search & Filtering
- `GET /bnbs/search` - Advanced BNB search
- `GET /bnbs/featured` - Featured properties
- `GET /bnbs/nearby` - Location-based search

## 🎯 Key Features Implementation

### State Management with Provider
```dart
class BnbProvider extends ChangeNotifier {
  List<Bnb> _bnbs = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Bnb> get bnbs => _bnbs;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Methods
  Future<void> fetchBnbs() async {
    // Implementation
  }
}
```

### Navigation with GoRouter
```dart
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/bnb/:id',
      builder: (context, state) => BnbDetailScreen(
        bnbId: state.params['id']!,
      ),
    ),
  ],
);
```

### Error Handling
```dart
class GlobalErrorHandler {
  static void showError(String message) {
    // Global error display
  }
  
  static void handleApiError(dynamic error) {
    // API error processing
  }
}
```

## 🛠️ Development Guidelines

### Code Style
- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Use meaningful variable and function names
- Add comprehensive comments for complex logic
- Maintain consistent file and folder naming

### Git Workflow
```bash
# Feature development
git checkout -b feature/search-filters
git commit -m "feat: add advanced search filters"
git push origin feature/search-filters

# Bug fixes
git checkout -b fix/login-validation
git commit -m "fix: resolve email validation issue"
```

### Performance Best Practices
- Use `const` constructors where possible
- Implement lazy loading for large lists
- Optimize image loading and caching
- Monitor app performance with Flutter DevTools

## 🚀 Deployment

### Web Deployment
```bash
flutter build web --release
# Deploy to your hosting provider
```

### Android APK
```bash
flutter build apk --release
# APK available in build/app/outputs/flutter-apk/
```

### App Store Deployment
```bash
flutter build ios --release
# Follow iOS deployment guidelines
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

### Code Review Checklist
- [ ] Code follows style guidelines
- [ ] Tests are included and passing
- [ ] Documentation is updated
- [ ] No breaking changes (or properly documented)
- [ ] Performance impact considered

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Design inspiration from leading hospitality apps
- Open source packages that made this possible
- WillingHost team for product requirements and feedback

## 📞 Support

For support and questions:
- Email: support@willinghost.com
- Documentation: [docs.willinghost.com](https://docs.willinghost.com)
- Issues: [GitHub Issues](https://github.com/your-repo/bnb-frontend/issues)

---

**WillingHost** - Making hospitality management simple and beautiful. 🏡✨
A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
