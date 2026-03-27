import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kaedoki/app.dart';

void main() {
  testWidgets('App displays title', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: KaedokiApp()),
    );
    expect(find.text('カエドキ'), findsOneWidget);
  });
}
