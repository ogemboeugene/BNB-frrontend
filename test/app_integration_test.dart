import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// import 'package:integration_test/integration_test.dart';
import 'package:bnb_frontend/main.dart' as app;

void main() {
  // IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('WillingHost BNB App Integration Tests', () {
    testWidgets('Complete user flow: login -> browse -> search -> view details', (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // Wait for splash screen to complete
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Should show login screen for unauthenticated users
      expect(find.text('Welcome Back!'), findsOneWidget);
      expect(find.text('Sign in to continue'), findsOneWidget);

      // Test login flow
      await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      
      // Tap login button
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      // Should navigate to home screen after successful login
      // Note: This assumes mock login succeeds
      expect(find.text('Welcome to WillingHost'), findsOneWidget);
      expect(find.text('Featured BNBs'), findsOneWidget);

      // Test navigation to BNB listing
      await tester.tap(find.text('View All BNBs'));
      await tester.pumpAndSettle();

      // Should show BNB list screen
      expect(find.text('Available BNBs'), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);

      // Test search functionality
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      // Should navigate to search screen
      expect(find.text('Search BNBs'), findsOneWidget);
      expect(find.text('Where do you want to go?'), findsOneWidget);

      // Enter search query
      await tester.enterText(
        find.widgetWithText(TextField, 'Where do you want to go?'), 
        'Miami'
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      // Should show search results
      // Note: This depends on mock data being available

      // Test filters
      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();

      // Should open filters screen
      expect(find.text('Search & Filters'), findsOneWidget);
      expect(find.text('Location'), findsOneWidget);
      expect(find.text('Price Range (per night)'), findsOneWidget);

      // Apply some filters
      await tester.enterText(find.widgetWithText(TextField, 'Min Price'), '100');
      await tester.enterText(find.widgetWithText(TextField, 'Max Price'), '300');
      
      // Select property type
      await tester.tap(find.text('Apartment'));
      await tester.pumpAndSettle();

      // Apply filters
      await tester.tap(find.text('Apply Filters'));
      await tester.pumpAndSettle();

      // Should return to search screen with filters applied
      expect(find.text('Search BNBs'), findsOneWidget);

      // Test BNB details view
      // Tap on first BNB card (if available)
      final bnbCards = find.byType(Card);
      if (bnbCards.evaluate().isNotEmpty) {
        await tester.tap(bnbCards.first);
        await tester.pumpAndSettle();

        // Should show BNB details screen
        // Note: The exact content depends on the BNB data
        expect(find.byType(AppBar), findsOneWidget);
        expect(find.byType(SingleChildScrollView), findsOneWidget);
      }

      // Test bottom navigation
      await tester.tap(find.byIcon(Icons.home));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to WillingHost'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      expect(find.text('Search BNBs'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pumpAndSettle();
      // Should show favorites or require implementation

      await tester.tap(find.byIcon(Icons.person));
      await tester.pumpAndSettle();
      // Should show profile screen
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('Guest vs Host role differences', (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // Test guest login
      await tester.enterText(find.byType(TextFormField).first, 'guest@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      // Guest should see search and booking options
      expect(find.text('Find Your Perfect Stay'), findsOneWidget);
      
      // Logout and test host login
      await tester.tap(find.byIcon(Icons.person));
      await tester.pumpAndSettle();
      
      // Note: Logout functionality would need to be implemented
      // For now, we'll assume we can switch users

      // Host login
      await tester.enterText(find.byType(TextFormField).first, 'host@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      // Host should see property management options
      expect(find.text('My Properties'), findsOneWidget);
      expect(find.text('Add New Property'), findsOneWidget);
    });

    testWidgets('Error handling and offline scenarios', (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // Test login with invalid credentials
      await tester.enterText(find.byType(TextFormField).first, 'invalid@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'wrongpassword');
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      // Should show error message
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Invalid credentials'), findsOneWidget);

      // Test form validation
      await tester.enterText(find.byType(TextFormField).first, 'invalid-email');
      await tester.tap(find.text('Login'));
      await tester.pump();

      // Should show validation error
      expect(find.text('Please enter a valid email'), findsOneWidget);

      // Test network error scenarios
      // Note: This would require mocking network failures
      // and observing how the app handles them
    });

    testWidgets('App performance and responsiveness', (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // Measure login flow performance
      final loginStartTime = DateTime.now();
      
      await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      final loginEndTime = DateTime.now();
      final loginDuration = loginEndTime.difference(loginStartTime);

      // Login should complete within reasonable time
      expect(loginDuration.inSeconds, lessThan(5));

      // Test scrolling performance in BNB list
      await tester.tap(find.text('View All BNBs'));
      await tester.pumpAndSettle();

      final scrollStartTime = DateTime.now();
      
      // Scroll through the list
      await tester.fling(
        find.byType(ListView),
        const Offset(0, -500),
        1000,
      );
      await tester.pumpAndSettle();

      final scrollEndTime = DateTime.now();
      final scrollDuration = scrollEndTime.difference(scrollStartTime);

      // Scrolling should be smooth and responsive
      expect(scrollDuration.inMilliseconds, lessThan(1000));

      // Test rapid navigation between screens
      for (int i = 0; i < 3; i++) {
        await tester.tap(find.byIcon(Icons.search));
        await tester.pumpAndSettle();
        
        await tester.tap(find.byIcon(Icons.home));
        await tester.pumpAndSettle();
      }

      // App should remain responsive after rapid navigation
      expect(find.text('Welcome to WillingHost'), findsOneWidget);
    });
  });
}