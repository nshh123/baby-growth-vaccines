import 'package:baby_growth_vaccines/main.dart';
import 'package:baby_growth_vaccines/repositories/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AuthRepository.instance.initialize(firebaseAvailable: false);
  });

  testWidgets('BabyCare EPI renders Firebase Auth gate cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BabyGrowthVaccinesApp());
    await tester.pumpAndSettle();

    expect(find.text('BabyCare EPI'), findsWidgets);
    expect(find.text('Sign In'), findsWidgets);
  });
}
