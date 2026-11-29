import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexbill/core/theme/app_colors.dart';
import 'package:nexbill/core/utils/currency_formatter.dart';
import 'package:nexbill/core/utils/date_formatter.dart';
import 'package:nexbill/features/categories/presentation/providers/categories_provider.dart';
import 'package:nexbill/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:nexbill/features/transactions/presentation/providers/transactions_provider.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(transactionsProvider.notifier).loadTransactions();
      ref.read(categoriesProvider.notifier).loadCategories();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showQuickAddCategoryDialog(
    BuildContext context,
    String defaultType,
    void Function(int newCategoryId) onCreated,
  ) {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: Text(
          'Tambah Kategori ${defaultType == 'expense' ? 'Pengeluaran' : 'Pemasukan'}',
        ),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Nama Kategori',
            hintText: defaultType == 'expense'
                ? 'Misal: Kopi, Laundry, Pulsa'
                : 'Misal: Bonus, Dividen, Hadiah',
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
                    type: defaultType,
                    icon: defaultType == 'expense'
                        ? 'shopping_bag'
                        : 'payments',
                    color: defaultType == 'expense' ? '#DC2626' : '#16A34A',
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

  void _showAddTransactionSheet(BuildContext context) {
    ref.read(categoriesProvider.notifier).loadCategories();
    final amountController = TextEditingController();
    final descController = TextEditingController();
    final notesController = TextEditingController();

    String selectedType = 'expense';
    int? selectedCategoryId;
    DateTime selectedDate = DateTime.now();
    String selectedPaymentMethod = 'Cash';

    final initialCats = ref
        .read(categoriesProvider)
        .categories
        .where((c) => c.type == selectedType)
        .toList();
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
            final activeCats = ref
                .read(categoriesProvider)
                .categories
                .where((c) => c.type == selectedType)
                .toList();
            if (selectedCategoryId == null ||
                !activeCats.any((c) => c.id == selectedCategoryId)) {
              if (activeCats.isNotEmpty) {
                selectedCategoryId = activeCats.first.id;
              } else {
                selectedCategoryId = null;
              }
            }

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
                          'Catat Transaksi Baru',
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
                    const SizedBox(height: 14),
                    // Income / Expense Toggle
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Pengeluaran')),
                            selected: selectedType == 'expense',
                            selectedColor: AppColors.expenseBackground,
                            labelStyle: TextStyle(
                              color: selectedType == 'expense'
                                  ? AppColors.expense
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (val) {
                              if (val) {
                                setSheetState(() {
                                  selectedType = 'expense';
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Pemasukan')),
                            selected: selectedType == 'income',
                            selectedColor: AppColors.incomeBackground,
                            labelStyle: TextStyle(
                              color: selectedType == 'income'
                                  ? AppColors.income
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (val) {
                              if (val) {
                                setSheetState(() {
                                  selectedType = 'income';
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Nominal Transaksi (Rp)',
                        prefixText: 'Rp ',
                        hintText: '50.000',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi Transaksi',
                        hintText: 'Misal: Makan Siang, Bensin, Gaji Freelance',
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Kategori Header & Selector
                    Consumer(
                      builder: (bCtx, watchRef, _) {
                        final catsList = watchRef
                            .watch(categoriesProvider)
                            .categories;
                        final activeCats = catsList
                            .where((c) => c.type == selectedType)
                            .toList();
                        if (selectedCategoryId == null ||
                            !activeCats.any(
                              (c) => c.id == selectedCategoryId,
                            )) {
                          if (activeCats.isNotEmpty) {
                            selectedCategoryId = activeCats.first.id;
                          } else {
                            selectedCategoryId = null;
                          }
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Kategori',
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
                                    _showQuickAddCategoryDialog(
                                      ctx,
                                      selectedType,
                                      (newId) {
                                        setSheetState(() {
                                          selectedCategoryId = newId;
                                        });
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (activeCats.isEmpty)
                              InkWell(
                                onTap: () {
                                  _showQuickAddCategoryDialog(
                                    ctx,
                                    selectedType,
                                    (newId) {
                                      setSheetState(() {
                                        selectedCategoryId = newId;
                                      });
                                    },
                                  );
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
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.add_circle_outline,
                                        size: 18,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Belum ada kategori ${selectedType == 'expense' ? 'pengeluaran' : 'pemasukan'}. Klik untuk tambah.',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              DropdownButtonFormField<int>(
                                value: selectedCategoryId,
                                decoration: const InputDecoration(
                                  hintText: 'Pilih kategori',
                                ),
                                items: activeCats.map((cat) {
                                  return DropdownMenuItem<int>(
                                    value: cat.id,
                                    child: Row(
                                      children: [
                                        Icon(
                                          cat.iconData,
                                          color: cat.parsedColor,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(cat.name),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  setSheetState(() => selectedCategoryId = val);
                                },
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    // Date & Payment Method row
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.calendar_today, size: 16),
                            label: Text(
                              DateFormatter.formatShort(selectedDate),
                            ),
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: ctx,
                                initialDate: selectedDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2030),
                              );
                              if (picked != null) {
                                setSheetState(() => selectedDate = picked);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedPaymentMethod,
                            decoration: const InputDecoration(
                              labelText: 'Metode Bayar',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Cash',
                                child: Text('Tunai (Cash)'),
                              ),
                              DropdownMenuItem(
                                value: 'BCA',
                                child: Text('BCA'),
                              ),
                              DropdownMenuItem(
                                value: 'GoPay',
                                child: Text('GoPay'),
                              ),
                              DropdownMenuItem(
                                value: 'OVO',
                                child: Text('OVO'),
                              ),
                              DropdownMenuItem(
                                value: 'Mandiri',
                                child: Text('Mandiri'),
                              ),
                              DropdownMenuItem(
                                value: 'Lainnya',
                                child: Text('Lainnya'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setSheetState(
                                  () => selectedPaymentMethod = val,
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Tambahan (Opsional)',
                        hintText: 'Tambahkan detail jika perlu',
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () async {
                        final rawAmount = amountController.text.replaceAll(
                          RegExp(r'[^0-9.]'),
                          '',
                        );
                        final amount = double.tryParse(rawAmount);

                        if (amount == null || amount <= 0) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('Nominal harus lebih dari 0.'),
                            ),
                          );
                          return;
                        }

                        if (descController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('Deskripsi transaksi wajib diisi.'),
                            ),
                          );
                          return;
                        }

                        if (selectedCategoryId == null) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('Pilih salah satu kategori.'),
                            ),
                          );
                          return;
                        }

                        final nav = Navigator.of(ctx);
                        final success = await ref
                            .read(transactionsProvider.notifier)
                            .addTransaction(
                              categoryId: selectedCategoryId!,
                              amount: amount,
                              type: selectedType,
                              description: descController.text.trim(),
                              transactionDate: selectedDate
                                  .toIso8601String()
                                  .substring(0, 10),
                              paymentMethod: selectedPaymentMethod,
                              notes: notesController.text.trim(),
                            );

                        if (success) {
                          nav.pop();
                          // Refresh dashboard juga
                          ref.read(dashboardProvider.notifier).refresh();
                        }
                      },
                      child: const Text('Simpan Transaksi'),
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: Column(
        children: [
          // Search & Filter Header
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari transaksi...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              ref
                                  .read(transactionsProvider.notifier)
                                  .setSearchQuery('');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  onChanged: (val) {
                    ref
                        .read(transactionsProvider.notifier)
                        .setSearchQuery(val.trim());
                  },
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('Semua'),
                        selected: state.selectedType == null,
                        onSelected: (_) => ref
                            .read(transactionsProvider.notifier)
                            .setTypeFilter(null),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Pengeluaran'),
                        selected: state.selectedType == 'expense',
                        selectedColor: AppColors.expenseBackground,
                        onSelected: (_) => ref
                            .read(transactionsProvider.notifier)
                            .setTypeFilter('expense'),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Pemasukan'),
                        selected: state.selectedType == 'income',
                        selectedColor: AppColors.incomeBackground,
                        onSelected: (_) => ref
                            .read(transactionsProvider.notifier)
                            .setTypeFilter('income'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // List Transaksi
          Expanded(
            child: state.isLoading && state.transactions.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () => ref
                        .read(transactionsProvider.notifier)
                        .loadTransactions(),
                    child: state.transactions.isEmpty
                        ? LayoutBuilder(
                            builder: (context, constraints) =>
                                SingleChildScrollView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minHeight: constraints.maxHeight,
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.receipt_long_outlined,
                                            size: 64,
                                            color: AppColors.textMuted
                                                .withValues(alpha: 0.5),
                                          ),
                                          const SizedBox(height: 16),
                                          const Text(
                                            'Belum ada transaksi ditemukan',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          const Text(
                                            'Tekan tombol + di bawah untuk mencatat transaksi baru.',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: state.transactions.length,
                            separatorBuilder: (_, index) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final tx = state.transactions[index];
                              final isIncome = tx.isIncome;
                              final cat = tx.category;

                              return Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: isIncome
                                        ? AppColors.incomeBackground
                                        : AppColors.expenseBackground,
                                    child: Icon(
                                      isIncome
                                          ? Icons.arrow_downward
                                          : Icons.arrow_upward,
                                      color: isIncome
                                          ? AppColors.income
                                          : AppColors.expense,
                                    ),
                                  ),
                                  title: Text(
                                    tx.description,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${DateFormatter.formatString(tx.transactionDate)} • ${cat?.name ?? 'Umum'} • ${tx.paymentMethod}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${isIncome ? '+' : '-'}${CurrencyFormatter.format(tx.amount)}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: isIncome
                                              ? AppColors.income
                                              : AppColors.expense,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 20,
                                          color: AppColors.textMuted,
                                        ),
                                        onPressed: () async {
                                          final confirm = await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              title: const Text(
                                                'Hapus Transaksi?',
                                              ),
                                              content: Text(
                                                'Transaksi "${tx.description}" sebesar ${CurrencyFormatter.format(tx.amount)} akan dihapus.',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(ctx, false),
                                                  child: const Text('Batal'),
                                                ),
                                                ElevatedButton(
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            AppColors.expense,
                                                      ),
                                                  onPressed: () =>
                                                      Navigator.pop(ctx, true),
                                                  child: const Text('Hapus'),
                                                ),
                                              ],
                                            ),
                                          );

                                          if (confirm == true) {
                                            await ref
                                                .read(
                                                  transactionsProvider.notifier,
                                                )
                                                .deleteTransaction(tx.id);
                                            ref
                                                .read(
                                                  dashboardProvider.notifier,
                                                )
                                                .refresh();
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTransactionSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Catat Transaksi'),
      ),
    );
  }
}
