import 'package:flutter_test/flutter_test.dart';
import 'package:sheen_apk/main.dart';

void main() {
  testWidgets('SHEEN APK home screen loads', (tester) async {
    await tester.pumpWidget(const SheenApp());
    expect(find.text('SHEEN APK'), findsOneWidget);
    expect(find.text('أفكارك تبدأ هنا'), findsOneWidget);
  });
}
