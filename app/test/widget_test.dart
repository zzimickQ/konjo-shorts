import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:konjo_shorts/app.dart';
import 'package:konjo_shorts/core/di/injection.dart';
import 'package:konjo_shorts/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:konjo_shorts/features/auth/presentation/bloc/auth_event.dart';

void main() {
  setUpAll(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await configureDependencies();
  });

  tearDownAll(() {
    getIt.reset();
  });

  testWidgets('shows splash first, then the login screen', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Restoring a session in the test environment fails, which resolves the
    // app to the unauthenticated login screen.
    getIt<AuthBloc>().add(const AuthStarted());

    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });
}
