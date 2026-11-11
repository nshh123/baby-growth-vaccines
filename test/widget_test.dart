import 'package:flutter_test/flutter_test.dart';
import 'package:baby_growth_vaccines/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('BabyCare app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BabyGrowthVaccinesApp());
    await tester.pumpAndSettle();

    // Verify main screen renders without crashing
    expect(find.text('BabyCare EPI'), findsWidgets);
  });
}
