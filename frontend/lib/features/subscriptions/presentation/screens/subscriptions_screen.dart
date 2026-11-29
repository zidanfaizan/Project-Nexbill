import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexbill/core/theme/app_colors.dart';
import 'package:nexbill/core/utils/currency_formatter.dart';
import 'package:nexbill/core/utils/date_formatter.dart';
import 'package:nexbill/features/categories/presentation/providers/categories_provider.dart';
import 'package:nexbill/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:nexbill/features/subscriptions/data/models/subscription_model.dart';
import 'package:nexbill/features/subscriptions/presentation/providers/subscriptions_provider.dart';
import 'package:nexbill/features/transactions/presentation/providers/transactions_provider.dart';

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  final Set<int> _paidSubscriptionIds = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(subscriptionsProvider.notifier).loadSubscriptions();
      ref.read(categoriesProvider.notifier).loadCategories();
    });
  }

  void _showQuickAddCategoryDialog(
    BuildContext context,
    void Function(int newCategoryId) onCreated,
  ) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Text('Tambah Kategori Pengeluaran'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nama Kategori',
            hintText: 'Misal: Streaming, SaaS, Cloud',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dlgCtx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              final nav = Navigator.of(dlgCtx);
              final newCat = await ref
                  .read(categoriesProvider.notifier)
                  .addCategory(
                    name: name,
                    type: 'expense',
                    icon: 'subscriptions',
                    color: '#2563EB',
                  );
              if (newCat != null) {
                nav.pop();
                onCreated(newCat.id);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showAddSubscriptionSheet(BuildContext context) {
    ref.read(categoriesProvider.notifier).loadCategories();
    final nameController = TextEditingController();
    final costController = TextEditingController();
    final notesController = TextEditingController();

    String selectedCycle = 'monthly';
    int? selectedCategoryId;
    DateTime startDate = DateTime.now();
    DateTime nextBillingDate = DateTime.now().add(const Duration(days: 30));
    int reminderDays = 3;

    final initialCats = ref.read(categoriesProvider).expenseCategories;
    if (initialCats.isNotEmpty) {
      selectedCategoryId = initialCats.first.id;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tambah Langganan Digital',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Layanan',
                        hintText: 'Misal: Spotify, Netflix, ChatGPT Plus',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: costController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Biaya per Siklus (Rp)',
                        prefixText: 'Rp ',
                        hintText: '54.990',
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: selectedCycle,
                      decoration: const InputDecoration(
                        labelText: 'Siklus Penagihan',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'weekly',
                          child: Text('Mingguan (Weekly)'),
                        ),
                        DropdownMenuItem(
                          value: 'monthly',
                          child: Text('Bulanan (Monthly)'),
                        ),
                        DropdownMenuItem(
                          value: 'quarterly',
                          child: Text('3 Bulan (Quarterly)'),
                        ),
                        DropdownMenuItem(
                          value: 'yearly',
                          child: Text('Tahunan (Yearly)'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() {
                            selectedCycle = val;
                            if (val == 'weekly') {
                              nextBillingDate = startDate.add(
                                const Duration(days: 7),
                              );
                            } else if (val == 'monthly') {
                              nextBillingDate = DateTime(
                                startDate.year,
                                startDate.month + 1,
                                startDate.day,
                              );
                            } else if (val == 'quarterly') {
                              nextBillingDate = DateTime(
                                startDate.year,
                                startDate.month + 3,
                                startDate.day,
                              );
                            } else if (val == 'yearly') {
                              nextBillingDate = DateTime(
                                startDate.year + 1,
                                startDate.month,
                                startDate.day,
                              );
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    // Kategori Header & Dropdown
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kategori Pengeluaran',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                          ),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text(
                            'Kategori Baru',
                            style: TextStyle(fontSize: 12),
                          ),
                          onPressed: () {
                            _showQuickAddCategoryDialog(ctx, (newId) {
                              setSheetState(() {
                                selectedCategoryId = newId;
                              });
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Consumer(
                      builder: (bCtx, watchRef, _) {
                        final expenseCats = watchRef
                            .watch(categoriesProvider)
                            .expenseCategories;
                        if (selectedCategoryId == null ||
                            !expenseCats.any(
                              (c) => c.id == selectedCategoryId,
                            )) {
                          if (expenseCats.isNotEmpty) {
                            selectedCategoryId = expenseCats.first.id;
                          } else {
                            selectedCategoryId = null;
                          }
                        }

                        if (expenseCats.isEmpty) {
                          return InkWell(
                            onTap: () {
                              _showQuickAddCategoryDialog(ctx, (newId) {
                                setSheetState(() {
                                  selectedCategoryId = newId;
                                });
                              });
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.add_circle_outline,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Belum ada kategori pengeluaran. Klik untuk tambah.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return DropdownButtonFormField<int>(
                          value: selectedCategoryId,
                          decoration: const InputDecoration(
                            hintText: 'Pilih kategori',
                          ),
                          items: expenseCats.map((c) {
                            return DropdownMenuItem<int>(
                              value: c.id,
                              child: Row(
                                children: [
                                  Icon(
                                    c.iconData,
                                    color: c.parsedColor,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(c.name),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setSheetState(() => selectedCategoryId = val),
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.event, size: 16),
                            label: Text(
                              'Mulai: ${DateFormatter.formatShort(startDate)}',
                            ),
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: ctx,
                                initialDate: startDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2030),
                              );
                              if (picked != null) {
                                setSheetState(() => startDate = picked);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.alarm, size: 16),
                            label: Text(
                              'Tempo: ${DateFormatter.formatShort(nextBillingDate)}',
                            ),
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: ctx,
                                initialDate: nextBillingDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2030),
                              );
                              if (picked != null) {
                                setSheetState(() => nextBillingDate = picked);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<int>(
                      value: reminderDays,
                      decoration: const InputDecoration(
                        labelText: 'Pengingat Otomatis',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 0,
                          child: Text('Pada hari jatuh tempo (H-0)'),
                        ),
                        DropdownMenuItem(
                          value: 1,
                          child: Text('1 hari sebelumnya (H-1)'),
                        ),
                        DropdownMenuItem(
                          value: 3,
                          child: Text('3 hari sebelumnya (H-3)'),
                        ),
                        DropdownMenuItem(
                          value: 7,
                          child: Text('7 hari sebelumnya (H-7)'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null)
                          if (val != null) {
                            setSheetState(() => reminderDays = val);
                          }
                      },
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Tambahan (Opsional)',
                        hintText: 'Misal: Paket Family bersama teman',
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () async {
                        final rawCost = costController.text.replaceAll(
                          RegExp(r'[^0-9.]'),
                          '',
                        );
                        final cost = double.tryParse(rawCost);

                        if (nameController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('Nama layanan wajib diisi.'),
                            ),
                          );
                          return;
                        }

                        if (cost == null || cost <= 0) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Biaya langganan harus lebih dari 0.',
                              ),
                            ),
                          );
                          return;
                        }

                        if (selectedCategoryId == null) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('Pilih kategori pengeluaran.'),
                            ),
                          );
                          return;
                        }

                        final nav = Navigator.of(ctx);
                        final success = await ref
                            .read(subscriptionsProvider.notifier)
                            .addSubscription(
                              categoryId: selectedCategoryId!,
                              name: nameController.text.trim(),
                              cost: cost,
                              billingCycle: selectedCycle,
                              startDate: startDate.toIso8601String().substring(
                                0,
                                10,
                              ),
                              nextBillingDate: nextBillingDate
                                  .toIso8601String()
                                  .substring(0, 10),
                              reminderDaysBefore: reminderDays,
                              notes: notesController.text.trim(),
                            );

                        if (success) {
                          nav.pop();
                          ref.read(dashboardProvider.notifier).refresh();
                        }
                      },
                      child: const Text('Simpan Langganan'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _handlePaySubscription(SubscriptionModel sub) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tandai Sudah Dibayar?'),
        content: Text(
          'Langganan "${sub.name}" sebesar ${CurrencyFormatter.format(sub.cost)} untuk siklus jatuh tempo ${DateFormatter.formatString(sub.nextBillingDate)} akan dicatat sebagai pengeluaran riil.\n\nTanggal jatuh tempo berikutnya akan dimajukan secara otomatis.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.income),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Bayar & Majukan'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final success = await ref
        .read(subscriptionsProvider.notifier)
        .markAsPaid(sub.id);
    if (!mounted) return;

    if (success) {
      setState(() {
        _paidSubscriptionIds.add(sub.id);
      });
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Pembayaran "${sub.name}" berhasil dicatat! Status tagihan diperbarui.',
          ),
          backgroundColor: AppColors.income,
        ),
      );
      // Sinkronkan transaksi & dashboard
      ref.read(transactionsProvider.notifier).loadTransactions();
      ref.read(dashboardProvider.notifier).refresh();
    } else {
      final error =
          ref.read(subscriptionsProvider).errorMessage ??
          'Gagal memproses pembayaran.';
      messenger.showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.expense),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(subscriptionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Langganan Digital')),
      body: state.isLoading && state.subscriptions.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () =>
                  ref.read(subscriptionsProvider.notifier).loadSubscriptions(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Card
                    Card(
                      color: AppColors.primaryLight.withValues(alpha: 0.35),
                      child: Padding(
                        padding: const EdgeInsets.all(18.0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.pie_chart_outline,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Total Estimasi Pengeluaran Bulanan',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${CurrencyFormatter.format(state.totalMonthlyEstimatedCost)} / bulan',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${state.activeCount} layanan langganan aktif',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Daftar Layanan Langganan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (state.subscriptions.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.subscriptions_outlined,
                                  size: 56,
                                  color: AppColors.textMuted,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Belum ada langganan digital',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Tekan tombol + di bawah untuk menambahkan langganan.',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.subscriptions.length,
                        separatorBuilder: (_, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final sub = state.subscriptions[index];
                          final days = sub.daysRemaining;
                          final isUrgent = days != null && days <= 3;
                          final isPaid = _paidSubscriptionIds.contains(sub.id);

                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: AppColors.primaryLight,
                                        child: const Icon(
                                          Icons.subscriptions,
                                          color: AppColors.primary,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              sub.name,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${CurrencyFormatter.format(sub.cost)} / ${sub.billingCycleLabel}',
                                              style: const TextStyle(
                                                color: AppColors.textPrimary,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                              ),
                                            ),
                                            if (sub.billingCycle !=
                                                'monthly') ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                '≈ ${CurrencyFormatter.format(sub.normalizedMonthlyCost)} / bulan',
                                                style: const TextStyle(
                                                  color:
                                                      AppColors.textSecondary,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isPaid
                                                  ? const Color(0xFFDCFCE7)
                                                  : (isUrgent
                                                        ? AppColors
                                                              .warningBackground
                                                        : const Color(
                                                            0xFFFEF3C7,
                                                          )),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: isPaid
                                                    ? const Color(0xFF16A34A)
                                                    : (isUrgent
                                                          ? AppColors.warning
                                                          : const Color(
                                                              0xFFF59E0B,
                                                            )),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  isPaid
                                                      ? Icons.check_circle
                                                      : (isUrgent
                                                            ? Icons
                                                                  .warning_amber_rounded
                                                            : Icons.schedule),
                                                  size: 11,
                                                  color: isPaid
                                                      ? const Color(0xFF16A34A)
                                                      : (isUrgent
                                                            ? AppColors.warning
                                                            : const Color(
                                                                0xFFD97706,
                                                              )),
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  isPaid
                                                      ? 'Sudah Dibayar'
                                                      : 'Belum Dibayar',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color: isPaid
                                                        ? const Color(
                                                            0xFF16A34A,
                                                          )
                                                        : (isUrgent
                                                              ? AppColors
                                                                    .warning
                                                              : const Color(
                                                                  0xFFD97706,
                                                                )),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            days != null
                                                ? (days <= 0
                                                      ? 'Tempo hari ini!'
                                                      : '$days hari lagi')
                                                : '-',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isUrgent
                                                  ? AppColors.warning
                                                  : AppColors.textSecondary,
                                              fontWeight: isUrgent
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const Divider(
                                    height: 1,
                                    color: AppColors.divider,
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_month,
                                            size: 14,
                                            color: AppColors.textSecondary,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Jatuh tempo: ${DateFormatter.formatString(sub.nextBillingDate)}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          if (isPaid)
                                            OutlinedButton.icon(
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor:
                                                    AppColors.income,
                                                side: const BorderSide(
                                                  color: AppColors.income,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 6,
                                                    ),
                                                textStyle: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              icon: const Icon(
                                                Icons.check,
                                                size: 14,
                                              ),
                                              label: const Text('Lunas'),
                                              onPressed: null,
                                            )
                                          else
                                            ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.primary,
                                                foregroundColor: Colors.white,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 8,
                                                    ),
                                                textStyle: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              icon: const Icon(
                                                Icons.payment,
                                                size: 14,
                                              ),
                                              label: const Text(
                                                'Bayar Tagihan',
                                              ),
                                              onPressed: () =>
                                                  _handlePaySubscription(sub),
                                            ),
                                          const SizedBox(width: 4),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              size: 18,
                                              color: AppColors.textMuted,
                                            ),
                                            onPressed: () async {
                                              final confirm = await showDialog<bool>(
                                                context: context,
                                                builder: (ctx) => AlertDialog(
                                                  title: const Text(
                                                    'Hapus Langganan?',
                                                  ),
                                                  content: Text(
                                                    'Langganan "${sub.name}" akan dihapus dari daftar aktif.',
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                            ctx,
                                                            false,
                                                          ),
                                                      child: const Text(
                                                        'Batal',
                                                      ),
                                                    ),
                                                    ElevatedButton(
                                                      style:
                                                          ElevatedButton.styleFrom(
                                                            backgroundColor:
                                                                AppColors
                                                                    .expense,
                                                          ),
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                            ctx,
                                                            true,
                                                          ),
                                                      child: const Text(
                                                        'Hapus',
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );

                                              if (confirm == true) {
                                                await ref
                                                    .read(
                                                      subscriptionsProvider
                                                          .notifier,
                                                    )
                                                    .deleteSubscription(sub.id);
                                                ref
                                                    .read(
                                                      dashboardProvider
                                                          .notifier,
                                                    )
                                                    .refresh();
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSubscriptionSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Langganan'),
      ),
    );
  }
}
