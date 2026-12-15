import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:udus_chat_mobile/main.dart';

void main() {
  testWidgets('SplashScreen displays app name and tagline', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    expect(find.text("udu's chat"), findsOneWidget);
    expect(find.text('Connect & chat globally'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
