import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:volhub/app/app.dart';

void main() {
  testWidgets('App loads welcome screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: VolHubApp()));
    await tester.pumpAndSettle();

    expect(find.text('VolunteerHub'), findsOneWidget);
  });
}
