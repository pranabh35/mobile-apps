import 'package:flutter_test/flutter_test.dart';
import 'package:medistore/main.dart';

void main() {
  testWidgets('App starts and shows the shop', (WidgetTester tester) async {
    await tester.pumpWidget(const MediStoreApp());
    expect(find.text('MediStore'), findsWidgets);
    expect(find.text('Paracetamol 500mg Tablets'), findsOneWidget);
  });
}
