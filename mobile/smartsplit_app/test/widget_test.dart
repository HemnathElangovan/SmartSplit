import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartsplit_app/main.dart';

void main() {
  testWidgets('SmartSplit app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SmartSplitApp()));
    await tester.pump();
    expect(find.text('SmartSplit'), findsOneWidget);
  });
}
