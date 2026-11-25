import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _onlyUnread = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(notificationsProvider.notifier).loadNotifications());
  }

  void _triggerTestNotification() async {
    await NotificationService().showInstantNotification(
      id: 9999,
      title: '🔔 Uji Notifikasi NexBill',
      body: 'Pengingat notifikasi lokal berhasil diaktifkan dengan prioritas tinggi!',
      payload: '/notifications',
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notifikasi lokal berhasil dikirim ke status bar perangkat.'),
          backgroundColor: AppColors.income,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationsProvider);
    final displayedList = _onlyUnread
        ? state.notifications.where((n) => !n.isRead).toList()
        : state.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pusat Pengingat & Notifikasi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            tooltip: 'Uji Notifikasi Perangkat',
            onPressed: _triggerTestNotification,
          ),
          if (state.unreadCount > 0)
            IconButton(
              icon: const Icon(Icons.done_all),
              tooltip: 'Tandai Semua Dibaca',
              onPressed: () {
                ref.read(notificationsProvider.notifier).markAllAsRead();
              },
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(notificationsProvider.notifier).loadNotifications();
        },
        child: Column(
          children: [
            // Filter Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppColors.surface,
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text('Semua (${state.notifications.length})'),
                    selected: !_onlyUnread,
                    selectedColor: AppColors.primaryLight,
                    labelStyle: TextStyle(
                      color: !_onlyUnread ? AppColors.primary : AppColors.textPrimary,
                      fontWeight: !_onlyUnread ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _onlyUnread = false);
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('Belum Dibaca (${state.unreadCount})'),
                    selected: _onlyUnread,
                    selectedColor: AppColors.warningBackground,
                    labelStyle: TextStyle(
                      color: _onlyUnread ? AppColors.warning : AppColors.textPrimary,
                      fontWeight: _onlyUnread ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _onlyUnread = true);
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),
            // Notification List
            Expanded(
              child: state.isLoading && state.notifications.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : displayedList.isEmpty
                      ? Center(
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.notifications_none,
                                    size: 64,
                                    color: AppColors.textMuted.withValues(alpha: 0.4),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    _onlyUnread
                                        ? 'Semua pengingat telah dibaca'
                                        : 'Tidak ada pengingat saat ini',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Jadwal pengingat jatuh tempo langganan akan muncul otomatis di sini.',
                                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 20),
                                  OutlinedButton.icon(
                                    icon: const Icon(Icons.notifications_active_outlined, size: 16),
                                    label: const Text('Kirim Pengingat Uji Coba'),
                                    onPressed: _triggerTestNotification,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: displayedList.length,
                          separatorBuilder: (_, index) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = displayedList[index];
                            return Card(
                              elevation: item.isRead ? 0 : 1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(
                                  color: item.isRead ? AppColors.border : AppColors.primary.withValues(alpha: 0.3),
                                ),
                              ),
                              color: item.isRead
                                  ? AppColors.surface
                                  : AppColors.primaryLight.withValues(alpha: 0.2),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                leading: CircleAvatar(
                                  radius: 20,
                                  backgroundColor: item.isRead ? AppColors.divider : AppColors.primaryLight,
                                  child: Icon(
                                    Icons.alarm,
                                    size: 20,
                                    color: item.isRead ? AppColors.textSecondary : AppColors.primary,
                                  ),
                                ),
                                title: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.subscriptionName ?? 'Pengingat Tagihan',
                                        style: TextStyle(
                                          fontWeight: item.isRead ? FontWeight.w500 : FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    if (!item.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      'Jatuh Tempo: ${DateFormatter.formatString(item.subscriptionDueDate)}',
                                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Nominal: ${CurrencyFormatter.format(item.subscriptionCost)}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: !item.isRead
                                    ? IconButton(
                                        icon: const Icon(Icons.check_circle_outline, color: AppColors.primary),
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
            ),
          ],
        ),
      ),
    );
  }
}
