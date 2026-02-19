import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/notification_item.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.bgDarkPrimary,
        appBar: AppBar(
          backgroundColor: AppColors.bgDarkPrimary,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Bildirim Merkezi',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            TextButton(
              onPressed: () {},
              child: const Text('Tümünü okundu işaretle', style: TextStyle(color: AppColors.primaryBlue, fontSize: 12)),
            )
          ],
          bottom: const TabBar(
            indicatorColor: AppColors.primaryBlue,
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.textSecondary,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: [
              Tab(text: 'Etkileşimler'),
              Tab(text: 'Sistem'),
              Tab(text: 'Davetler'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildInteractionsList(),
            _buildSystemList(),
            _buildInvitesList(),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractionsList() {
    return ListView(
      padding: const EdgeInsets.only(top: 16),
      children: [
        NotificationItem(
          type: NotificationType.interaction,
          avatarUrl: 'https://i.pravatar.cc/150?u=10',
          title: 'Sarah notlarını beğendi',
          subtitle: 'Makroekonomi: Hafta 4 - Arz & Talep Dengesi notun için.',
          timeAgo: 'ŞİMDİ',
          isUnread: true,
        ),
        NotificationItem(
          type: NotificationType.interaction,
          avatarUrl: 'https://i.pravatar.cc/150?u=11',
          title: 'James yorum yaptı',
          subtitle: '"Bu formüller hayat kurtarıcı! Paylaştığın için teşekkürler."',
          timeAgo: '5dk ÖNCE',
        ),
      ],
    );
  }

  Widget _buildSystemList() {
    return ListView(
      padding: const EdgeInsets.only(top: 16),
      children: const [
        NotificationItem(
          type: NotificationType.system,
          avatarUrl: 'system',
          title: 'AI Özeti Hazır',
          subtitle: 'NoteShare AI "Psikolojiye Giriş" için 5 dakikalık bir özet oluşturdu.',
          timeAgo: '1s ÖNCE',
        ),
         NotificationItem(
          type: NotificationType.system,
          avatarUrl: 'system',
          title: 'Haftalık Çalışma İstatistikleri',
          subtitle: 'Bu hafta not katkı sağlayanlar arasında ilk %5\'tesiniz! Harika gidiyorsunuz.',
          timeAgo: 'DÜN',
        ),
      ],
    );
  }

  Widget _buildInvitesList() {
    return ListView(
      padding: const EdgeInsets.only(top: 16),
      children: [
        NotificationItem(
          type: NotificationType.invite,
          avatarUrl: 'https://i.pravatar.cc/150?u=15',
          title: 'İşbirliği İsteği',
          subtitle: 'Kevin Lee seni "Final Projesi - Sanat Tarihi" notunu düzenlemeye davet etti.',
          timeAgo: '3s ÖNCE',
          trailingAction: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Kabul Et'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.borderColor),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Reddet'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
