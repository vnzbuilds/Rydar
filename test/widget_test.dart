import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/app/app.dart';

void main() {
  testWidgets('RYDAR app launches splash', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RydarApp()));
    expect(find.text('RYDAR'), findsOneWidget);
    expect(find.text('Check before you book.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });
}
