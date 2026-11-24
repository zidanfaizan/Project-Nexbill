import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexbill/main.dart';

void main() {
  testWidgets('NexBillApp renders dashboard smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: NexBillApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Verifikasi identitas dan komponen dasar
    expect(find.text('NexBill'), findsOneWidget);
    expect(find.text('Total Saldo Bersih'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Langganan'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });
}
