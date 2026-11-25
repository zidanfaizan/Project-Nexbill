import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexbill/core/services/notification_service.dart';
import 'package:nexbill/core/theme/app_colors.dart';
import 'package:nexbill/features/auth/presentation/providers/auth_provider.dart';
import 'package:nexbill/features/subscriptions/presentation/providers/subscriptions_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isSyncing = false;

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.account_balance_wallet, color: AppColors.primary),
            SizedBox(width: 10),
            Text('NexBill'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aplikasi Pencatatan Keuangan dan Pengelolaan Langganan Digital',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'Dikembangkan sebagai tugas besar mata kuliah Pemrograman Lanjut (S1 Teknik Komputer).\n\n'
              'Arsitektur: Flutter 3.50 + Riverpod + GoRouter + Dio + Laravel 11 + Sanctum + SQLite / MySQL.\n\n'
              'Standar OOP, Clean Architecture, Defensive Programming, dan Multi-Tenant Isolation teruji secara otomatis.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final user = ref.read(authProvider).user;
    final nameController = TextEditingController(text: user?.name ?? '');
    String selectedCurrency = user?.currency ?? 'IDR';

    showDialog(
      context: context,
      builder: (dlgCtx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Ubah Profil Pengguna'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    hintText: 'Masukkan nama Anda',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCurrency,
                  decoration: const InputDecoration(
                    labelText: 'Mata Uang Utama',
                    prefixIcon: Icon(Icons.monetization_on_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'IDR', child: Text('IDR - Rupiah Indonesia')),
                    DropdownMenuItem(value: 'USD', child: Text('USD - US Dollar')),
                    DropdownMenuItem(value: 'EUR', child: Text('EUR - Euro')),
                    DropdownMenuItem(value: 'SGD', child: Text('SGD - Singapore Dollar')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setDlgState(() => selectedCurrency = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dlgCtx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newName = nameController.text.trim();
                if (newName.isEmpty) return;

                final nav = Navigator.of(dlgCtx);
                final messenger = ScaffoldMessenger.of(context);

                final success = await ref.read(authProvider.notifier).updateProfile(
                      name: newName,
                      currency: selectedCurrency,
                    );

                if (success) {
                  nav.pop();
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Profil berhasil diperbarui.'),
                      backgroundColor: AppColors.income,
                    ),
                  );
                } else {
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Gagal memperbarui profil.'),
                      backgroundColor: AppColors.expense,
                    ),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _testInstantNotification(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await NotificationService().showInstantNotification(
      id: 999,
      title: '🔔 Uji Notifikasi NexBill',
      body: 'Pengingat notifikasi tagihan jatuh tempo aktif dan berfungsi normal!',
    );
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Notifikasi pengujian dikirim ke perangkat Anda.'),
        backgroundColor: AppColors.income,
      ),
    );
  }

  void _requestNotificationPermission(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final granted = await NotificationService().requestPermissions();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          granted
              ? 'Izin notifikasi telah diberikan.'
              : 'Izin notifikasi tidak diberikan atau ditolak oleh sistem.',
        ),
        backgroundColor: granted ? AppColors.income : AppColors.expense,
      ),
    );
  }

  void _syncReminders(BuildContext context) async {
    setState(() => _isSyncing = true);
    final messenger = ScaffoldMessenger.of(context);

    await ref.read(subscriptionsProvider.notifier).loadSubscriptions();
    final subs = ref.read(subscriptionsProvider).subscriptions;
    await NotificationService().syncSubscriptionsReminders(subs);

    setState(() => _isSyncing = false);
    messenger.showSnackBar(
      SnackBar(
        content: Text('${subs.length} jadwal tagihan berhasil disinkronkan ke kalender notifikasi.'),
        backgroundColor: AppColors.income,
      ),
    );
  }

  void _handleLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text(
          'Sesi aktif Anda akan dicabut dan token autentikasi akan dihapus dari penyimpanan aman.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(authProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.primaryLight,
                        child: Text(
                          user != null && user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? 'Pengguna NexBill',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              user?.email ?? 'email@example.com',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Mata Uang: ${user?.currency ?? 'IDR'}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showEditProfileDialog(context),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Ubah Profil & Mata Uang'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Notification Settings Card
          const Text(
            'Pengaturan Notifikasi & Pengingat',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.mail_outline, color: AppColors.primary),
                  title: const Text('Pengingat via Email'),
                  subtitle: const Text('Terima email H-3 sebelum tagihan jatuh tempo'),
                  value: user?.emailReminderEnabled ?? true,
                  activeColor: AppColors.primary,
                  onChanged: (val) async {
                    final success = await ref
                        .read(authProvider.notifier)
                        .updateProfile(emailReminderEnabled: val);
                    if (context.mounted && success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            val
                                ? 'Pengingat email diaktifkan.'
                                : 'Pengingat email dinonaktifkan.',
                          ),
                          backgroundColor: AppColors.income,
                        ),
                      );
                    }
                  },
                ),
                const Divider(height: 1, color: AppColors.divider),
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined, color: AppColors.primary),
                  title: const Text('Izin Notifikasi Sistem'),
                  subtitle: const Text('Pastikan izin sistem aktif agar pengingat muncul'),
                  trailing: TextButton(
                    onPressed: () => _requestNotificationPermission(context),
                    child: const Text('Cek Izin'),
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                ListTile(
                  leading: const Icon(Icons.notification_important_outlined, color: AppColors.primary),
                  title: const Text('Uji Notifikasi Lokal'),
                  subtitle: const Text('Kirim notifikasi simulasi ke status bar'),
                  trailing: OutlinedButton(
                    onPressed: () => _testInstantNotification(context),
                    child: const Text('Tes Sekarang'),
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                ListTile(
                  leading: const Icon(Icons.sync, color: AppColors.primary),
                  title: const Text('Sinkronkan Pengingat'),
                  subtitle: const Text('Jadwalkan ulang seluruh alarm jatuh tempo'),
                  trailing: _isSyncing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : TextButton(
                          onPressed: () => _syncReminders(context),
                          child: const Text('Sinkronkan'),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Fitur & Manajemen
          const Text(
            'Fitur & Manajemen',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.category_outlined, color: AppColors.primary),
                  title: const Text('Manajemen Kategori'),
                  subtitle: const Text('Atur kategori pemasukan & pengeluaran'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/categories'),
                ),
                const Divider(height: 1, color: AppColors.divider),
                ListTile(
                  leading: const Icon(Icons.history_toggle_off, color: AppColors.primary),
                  title: const Text('Pusat Notifikasi'),
                  subtitle: const Text('Lihat notifikasi tagihan jatuh tempo'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/notifications'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Informasi Aplikasi
          const Text(
            'Informasi Aplikasi',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline, color: AppColors.primary),
                  title: const Text('Tentang NexBill'),
                  subtitle: const Text('Versi 1.0.0 — Tugas Besar Pemrograman Lanjut'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showAboutDialog(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Logout Button
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.expense,
              side: const BorderSide(color: AppColors.expense),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.logout, color: AppColors.expense),
            label: const Text('Keluar dari Akun (Logout)'),
            onPressed: () => _handleLogout(context),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
