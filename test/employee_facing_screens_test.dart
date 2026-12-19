import 'package:facility_management/providers/security_provider.dart';
import 'package:facility_management/providers/theme_provider.dart';
import 'package:facility_management/services/auth_service.dart';
import 'package:facility_management/services/secure_storage_service.dart';
import 'package:facility_management/ui/screens/lock_screen.dart';
import 'package:facility_management/ui/screens/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemorySecureStorage extends FlutterSecureStorage {
  _InMemorySecureStorage() : super();

  final Map<String, String> _values = {};

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      _values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _values.remove(key);
  }
}

class _TestAuthService extends AuthService {
  _TestAuthService({required this.biometricAvailable});

  final bool biometricAvailable;

  @override
  Future<bool> isBiometricAvailable() async => biometricAvailable;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('four-digit PIN setup and unlock use four indicators', (
    tester,
  ) async {
    final security = SecurityProvider(
      secureStorage: SecureStorageService(storage: _InMemorySecureStorage()),
      authService: _TestAuthService(biometricAvailable: true),
    );
    await security.initialize();
    addTearDown(security.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<SecurityProvider>.value(
        value: security,
        child: MaterialApp(
          home: Consumer<SecurityProvider>(
            builder: (context, security, _) => security.isLocked
                ? LockScreen(onUnlocked: () {})
                : const Scaffold(body: Center(child: Text('Unlocked'))),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_indicatorCount(tester), 4);
    await _enterPin(tester, '1234');
    expect(find.text('Confirm Your 4-Digit PIN'), findsOneWidget);

    await _enterPin(tester, '1234');
    await tester.pump();
    expect(find.text('Enable Biometric Unlock?'), findsOneWidget);

    await tester.tap(find.text('Not Now'));
    await tester.pumpAndSettle();
    expect(find.text('Unlocked'), findsOneWidget);

    security.lockApp();
    await tester.pumpAndSettle();
    expect(_indicatorCount(tester), 4);

    await _enterPin(tester, '1234');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Unlocked'), findsOneWidget);
    security.lockApp();
  });

  testWidgets('setup lets a user choose a six-digit PIN', (tester) async {
    final security = SecurityProvider(
      secureStorage: SecureStorageService(storage: _InMemorySecureStorage()),
      authService: _TestAuthService(biometricAvailable: false),
    );
    await security.initialize();
    addTearDown(security.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<SecurityProvider>.value(
        value: security,
        child: MaterialApp(home: LockScreen(onUnlocked: () {})),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('6 digits'));
    await tester.pumpAndSettle();
    expect(_indicatorCount(tester), 6);
  });

  testWidgets('settings hides developer tools and privacy text is plain language', (
    tester,
  ) async {
    final theme = ThemeProvider();
    final security = SecurityProvider(
      secureStorage: SecureStorageService(storage: _InMemorySecureStorage()),
      authService: _TestAuthService(biometricAvailable: false),
    );
    addTearDown(theme.dispose);
    addTearDown(security.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>.value(value: theme),
          ChangeNotifierProvider<SecurityProvider>.value(value: security),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Database Status'), findsNothing);
    expect(find.text('Load Sample Data'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Your Data & Privacy'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Your Data & Privacy'), findsOneWidget);

    await tester.tap(find.text('Your Data & Privacy'));
    await tester.pumpAndSettle();
    expect(find.text('Your information stays on this device'), findsOneWidget);
    expect(find.textContaining('SQLCipher'), findsNothing);
    expect(find.textContaining('PBKDF2'), findsNothing);
    expect(find.textContaining('AES-256'), findsNothing);
  });
}

int _indicatorCount(WidgetTester tester) {
  final row = tester.widget<Row>(find.byKey(const ValueKey('pin-indicators')));
  return row.children.length;
}

Future<void> _enterPin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.text(digit));
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 300));
}
