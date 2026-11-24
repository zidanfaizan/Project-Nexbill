import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pusat Pengingat & Notifikasi'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.notifications.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_none, size: 64, color: AppColors.textMuted.withValues(alpha: 0.5)),
                      const SizedBox(height: 16),
                      const Text(
                        'Tidak ada pengingat saat ini',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Jadwal pengingat jatuh tempo langganan akan muncul di sini.',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.notifications.length,
                  separatorBuilder: (_, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = state.notifications[index];
                    return Card(
                      color: item.isRead ? AppColors.surface : AppColors.primaryLight.withValues(alpha: 0.25),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: item.isRead ? AppColors.divider : AppColors.primaryLight,
                          child: Icon(
                            Icons.alarm,
                            color: item.isRead ? AppColors.textSecondary : AppColors.primary,
                          ),
                        ),
                        title: Text(
                          item.subscriptionName ?? 'Pengingat Tagihan',
                          style: TextStyle(
                            fontWeight: item.isRead ? FontWeight.w500 : FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Jatuh Tempo: ${DateFormatter.formatString(item.subscriptionDueDate)}'),
                            Text('Nominal: ${CurrencyFormatter.format(item.subscriptionCost)}'),
                          ],
                        ),
                        trailing: !item.isRead
                            ? IconButton(
                                icon: const Icon(Icons.mark_email_read_outlined, color: AppColors.primary),
                                tooltip: 'Tandai telah dibaca',
                                onPressed: () {
                                  ref.read(notificationsProvider.notifier).markAsRead(item.id);
                                },
                              )
                            : null,
                      ),
                    );
                  },
                ),
    );
  }
}
