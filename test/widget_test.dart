import 'package:flutter_test/flutter_test.dart';
import 'package:skill_swap/main.dart';

void main() {
  testWidgets('Login screen renders when no session exists',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SkillSwapApp(initialUser: null));
    expect(find.text('Skill Swap'), findsOneWidget);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Create Student Account'), findsOneWidget);
  });
}
