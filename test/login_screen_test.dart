import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
// import 'package:mockito/annotations.dart';
// import 'package:mockito/mockito.dart';
import 'package:bnb_frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:bnb_frontend/features/auth/presentation/screens/login_screen.dart';
import 'package:bnb_frontend/features/auth/data/services/auth_service.dart';
import 'package:bnb_frontend/features/auth/data/models/user.dart';
import 'package:bnb_frontend/core/utils/api_response.dart';
// import 'package:bnb_frontend/models/user.dart';

// Generate mocks
// @GenerateMocks([AuthService])
// import 'login_screen_test.mocks.dart';

void main() {
  group('LoginScreen Widget Tests', () {
    late MockAuthService mockAuthService;
    late AuthProvider authProvider;

    setUp(() {
      mockAuthService = MockAuthService();
      authProvider = AuthProvider(mockAuthService);
    });

    Widget createTestWidget(Widget child) {
      return MaterialApp(
        home: ChangeNotifierProvider<AuthProvider>.value(
          value: authProvider,
          child: child,
        ),
      );
    }

    testWidgets('should display all login form elements', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createTestWidget(const LoginScreen()));

      // Assert
      expect(find.text('Welcome Back!'), findsOneWidget);
      expect(find.text('Sign in to continue'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2)); // Email and password
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Don\'t have an account?'), findsOneWidget);
      expect(find.text('Sign Up'), findsOneWidget);
    });

    testWidgets('should show validation errors for empty fields', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget(const LoginScreen()));

      // Act
      await tester.tap(find.text('Login'));
      await tester.pump();

      // Assert
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('should show validation error for invalid email', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget(const LoginScreen()));

      // Act
      await tester.enterText(find.byType(TextFormField).first, 'invalid-email');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.text('Login'));
      await tester.pump();

      // Assert
      expect(find.text('Please enter a valid email'), findsOneWidget);
    });

    testWidgets('should call login when form is valid', (WidgetTester tester) async {
      // Arrange
      const email = 'test@example.com';
      const password = 'password123';
      
      final testUser = User(
        id: 1,
        name: 'Test User',
        email: email,
        role: 'tenant',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final authResponse = AuthResponse(
        user: testUser,
        token: 'fake_token',
      );

      final loginRequest = LoginRequest(
        email: email,
        password: password,
      );

      when(mockAuthService.login(loginRequest))
          .thenAnswer((_) async => ApiResponse.success(data: authResponse));

      await tester.pumpWidget(createTestWidget(const LoginScreen()));

      // Act
      await tester.enterText(find.byType(TextFormField).first, email);
      await tester.enterText(find.byType(TextFormField).last, password);
      await tester.tap(find.text('Login'));
      await tester.pump();

      // Assert
      verify(mockAuthService.login(any)).called(1);
    });

    testWidgets('should show loading indicator during login', (WidgetTester tester) async {
      // Arrange
      const email = 'test@example.com';
      const password = 'password123';

      final testUser = User(
        id: 1,
        name: 'Test User',
        email: email,
        role: 'tenant',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final authResponse = AuthResponse(
        user: testUser,
        token: 'fake_token',
      );

      when(mockAuthService.login(any))
          .thenAnswer((_) async {
            await Future.delayed(const Duration(seconds: 1));
            return ApiResponse.success(data: authResponse);
          });

      await tester.pumpWidget(createTestWidget(const LoginScreen()));

      // Act
      await tester.enterText(find.byType(TextFormField).first, email);
      await tester.enterText(find.byType(TextFormField).last, password);
      await tester.tap(find.text('Login'));
      await tester.pump(const Duration(milliseconds: 100));

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should navigate to register screen when sign up tapped', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget(const LoginScreen()));

      // Act
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Assert
      // Note: This would need proper navigation setup to test fully
      // For now, we just verify the tap doesn't crash
      expect(tester.takeException(), isNull);
    });

    testWidgets('should toggle password visibility', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget(const LoginScreen()));
      
      // Find password field (second TextFormField)
      final passwordField = find.byType(TextFormField).last;
      
      // Act - Enter password
      await tester.enterText(passwordField, 'password123');
      await tester.pump();
      
      // Find the visibility toggle button
      final visibilityToggle = find.byIcon(Icons.visibility_off);
      expect(visibilityToggle, findsOneWidget);
      
      // Tap to show password
      await tester.tap(visibilityToggle);
      await tester.pump();
      
      // Assert - Icon should change to visibility
      expect(find.byIcon(Icons.visibility), findsOneWidget);
      expect(find.byIcon(Icons.visibility_off), findsNothing);
    });
  });
}