import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primaryLight,
                    child: const Icon(Icons.person, color: AppColors.primary, size: 32),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pengguna NexBill',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'user@example.com',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const ListTile(
            leading: Icon(Icons.category_outlined, color: AppColors.primary),
            title: Text('Manajemen Kategori'),
            trailing: Icon(Icons.chevron_right),
          ),
          const Divider(color: AppColors.divider),
          const ListTile(
            leading: Icon(Icons.notifications_active_outlined, color: AppColors.primary),
            title: Text('Pengaturan Notifikasi'),
            trailing: Icon(Icons.chevron_right),
          ),
          const Divider(color: AppColors.divider),
          const ListTile(
            leading: Icon(Icons.info_outline, color: AppColors.primary),
            title: Text('Tentang NexBill (Tubes Pemrograman Lanjut)'),
            subtitle: Text('Versi 1.0.0'),
          ),
        ],
      ),
    );
  }
}
