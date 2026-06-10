import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:pettah_pulse/app.dart';
import 'package:pettah_pulse/providers/auth_provider.dart';
import 'package:pettah_pulse/providers/shop_provider.dart';
import 'package:pettah_pulse/providers/theme_provider.dart';

void main() {
  // Setup test environment
  setUpAll(() {
    // Ensure any async operations are handled
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('MyApp should build successfully', (WidgetTester tester) async {
    // Create instances of providers
    final authProvider = AuthProvider();
    final shopProvider = ShopProvider();
    final themeProvider = ThemeProvider();
    
    // Build the app with required providers
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider<ShopProvider>.value(value: shopProvider),
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ],
        child: const MyApp(),
      ),
    );
    
    // Wait for any async initialization
    await tester.pumpAndSettle();
    
    // Verify that the app builds without errors
    expect(find.byType(MyApp), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}