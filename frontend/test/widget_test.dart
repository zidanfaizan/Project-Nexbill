import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nexbill/main.dart';
import 'package:nexbill/features/auth/presentation/providers/auth_provider.dart';
import 'package:nexbill/features/auth/data/models/user_model.dart';
import 'package:nexbill/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:nexbill/features/dashboard/data/models/dashboard_models.dart';

class FakeAuthNotifier extends StateNotifier<AuthState>
    implements AuthNotifier {
  FakeAuthNotifier(super.initial);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<void> checkAuthStatus() async {}

  @override
  Future<bool> login(String email, String password) async => true;

  @override
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String currency = 'IDR',
  }) async => true;

  @override
  Future<void> logout() async {}
}

class FakeDashboardNotifier extends StateNotifier<DashboardState>
    implements DashboardNotifier {
  FakeDashboardNotifier(super.initial);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<void> loadDashboard({int? month, int? year}) async {}

  @override
  Future<void> refresh() async {}
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  testWidgets('NexBillApp renders login screen when unauthenticated', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(
            (ref) => FakeAuthNotifier(
              const AuthState(status: AuthStatus.unauthenticated),
            ),
          ),
        ],
        child: const NexBillApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('NexBill'), findsWidgets);
    expect(find.text('Alamat Email'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('NexBillApp renders dashboard shell when authenticated', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(
            (ref) => FakeAuthNotifier(
              AuthState(
                status: AuthStatus.authenticated,
                user: UserModel(
                  id: 1,
                  name: 'Test User',
                  email: 'test@example.com',
                  currency: 'IDR',
                  emailReminderEnabled: true,
                ),
              ),
            ),
          ),
          dashboardProvider.overrideWith(
            (ref) => FakeDashboardNotifier(
              DashboardState(
                isLoading: false,
                summary: DashboardSummaryModel(
                  month: 11,
                  year: 2026,
                  totalIncome: 10000000,
                  totalExpense: 2500000,
                  netBalance: 7500000,
                  activeSubscriptionsCount: 3,
                  estimatedMonthlySubscriptionCost: 150000,
                  upcomingSubscriptions: [],
                  recentTransactions: [],
                ),
              ),
            ),
          ),
        ],
        child: const NexBillApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('NexBill'), findsWidgets);
    expect(find.textContaining('Total Saldo Bersih'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Langganan'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });
}
