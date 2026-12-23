import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umbrella_sort/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('splash reaches home with Play', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const UmbrellaSortApp());
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      if (find.text('Play').evaluate().isNotEmpty) break;
    }
    expect(find.text('Umbrella Sort'), findsWidgets);
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Level map'), findsOneWidget);
  });
}
