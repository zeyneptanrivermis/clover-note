import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../../core/theme/theme_manager.dart';
import '../../../../core/network/network.dart';
import '../../../../core/router/app_router.dart';
import '../../../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../../../features/profile/data/models/profile_model.dart';
import '../../../../features/profile/data/repositories/profile_repository.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final ProfileRepository _profileRepository = ProfileRepository();
  ProfileModel? _profile;
  bool _isLoading = true;
  bool _isDeleting = false;

  bool get isDarkMode => ThemeManager().isDarkMode;
  bool socialNotifications = true;
  bool communityActivity = true;
  bool academicAlerts = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      setState(() => _isLoading = true);
      final profile = await _profileRepository.getProfile();
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading profile in settings: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.n50,
      body: Stack(
        children: [
          _isLoading 
            ? const Center(child: CircularProgressIndicator(color: AppColors.brandPrimary))
            : CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  _buildSliverAppBar(isDark),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 120),
                      child: Column(
                        children: [
                          _buildProfileCard(isDark),
                          const SizedBox(height: 24),
                          _buildIOSGroup(
                            isDark: isDark,
                            children: [
                              _buildAppearanceItem(isDark),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _buildIOSGroup(
                            title: 'BİLDİRİM TERCİHLERİ',
                            isDark: isDark,
                            children: [
                              _buildSwitchItem(
                                'Sosyal Etkileşimler',
                                Icons.notifications,
                                AppColors.errorPrimary,
                                socialNotifications,
                                (v) => setState(() => socialNotifications = v),
                              ),
                              _buildSwitchItem(
                                'Topluluk Aktivitesi',
                                Icons.groups,
                                AppColors.brandPrimary,
                                communityActivity,
                                (v) => setState(() => communityActivity = v),
                              ),
                              _buildSwitchItem(
                                'Akademik Uyarılar',
                                Icons.school,
                                AppColors.warningPrimary,
                                academicAlerts,
                                (v) => setState(() => academicAlerts = v),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _buildSecuritySection(isDark),
                          const SizedBox(height: 24),
                          _buildOwnerModerationSection(isDark),
                          const SizedBox(height: 24),
                          _buildAccountActions(isDark),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
          if (!_isLoading) _buildBottomSearch(isDark),
          if (_isDeleting)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator(color: AppColors.brandPrimary)),
            ),
        ],
      ),
    );
  }

  SliverAppBar _buildSliverAppBar(bool isDark) {
    return SliverAppBar(
      expandedHeight: 100.0,
      floating: false,
      pinned: true,
      elevation: 0,
      scrolledUnderElevation: 1,
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.n50,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: Icon(
          Icons.arrow_back_ios_new,
          size: 20,
          color: isDark ? AppColors.white : AppColors.n900,
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsetsDirectional.only(start: 16, bottom: 12),
        centerTitle: false,
        title: Text(
          'Ayarlar',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: isDark ? AppColors.white : AppColors.n900,
            letterSpacing: -0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? AppColors.white12 : AppColors.black12, width: 0.5),
        ),
        child: InkWell(
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const EditProfilePage()),
            );
            if (result == true) _loadProfile();
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.brandPrimary.withOpacity(0.1),
                  backgroundImage: (_profile?.avatarUrl != null && _profile!.avatarUrl!.isNotEmpty)
                      ? NetworkImage(_profile!.avatarUrl!)
                      : null,
                  child: (_profile?.avatarUrl == null || _profile!.avatarUrl!.isEmpty)
                      ? const Icon(Icons.person, size: 30, color: AppColors.brandPrimary)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _profile?.fullName ?? 'Zeynep Tanrıvermiş',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.white : AppColors.n900,
                        ),
                      ),
                      Text(
                        'Hesap, Güvenlik ve Diğerleri',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.lightSubtle,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.lightSubtle, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIOSGroup({required List<Widget> children, bool isDark = false, String? title}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 8),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightSubtle,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? AppColors.white12 : AppColors.black12, width: 0.5),
            ),
            child: Column(
              children: children.asMap().entries.map((entry) {
                final index = entry.key;
                final widget = entry.value;
                return Column(
                  children: [
                    widget,
                    if (index < children.length - 1)
                      Divider(
                        height: 1,
                        indent: 56,
                        color: isDark ? AppColors.white12 : AppColors.black12,
                      ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIOSItem({
    required String title,
    required IconData icon,
    required Color iconColor,
    String? trailingText,
    Widget? trailingWidget,
    VoidCallback? onTap,
    bool isDark = false,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: iconColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: isDark ? AppColors.white : AppColors.n900,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(
              trailingText,
              style: TextStyle(color: AppColors.lightSubtle, fontSize: 15),
            ),
          if (trailingWidget != null) trailingWidget,
          const SizedBox(width: 4),
          Icon(Icons.chevron_right, color: AppColors.lightSubtle.withOpacity(0.5), size: 20),
        ],
      ),
    );
  }

  Widget _buildAppearanceItem(bool isDark) {
    return _buildIOSItem(
      title: 'Görünüm',
      icon: isDarkMode ? Icons.dark_mode : Icons.light_mode,
      iconColor: AppColors.brandPrimary,
      isDark: isDark,
      trailingText: isDarkMode ? 'Karanlık' : 'Aydınlık',
      onTap: () {
        ThemeManager().toggleTheme(!isDarkMode);
        setState(() {});
      },
    );
  }

  Widget _buildSwitchItem(
    String title,
    IconData icon,
    Color iconColor,
    bool value,
    Function(bool) onChanged,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: iconColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: isDark ? AppColors.white : AppColors.n900,
        ),
      ),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.brandPrimary,
      ),
    );
  }

  Widget _buildSecuritySection(bool isDark) {
    return _buildIOSGroup(
      title: 'GÜVENLİK',
      isDark: isDark,
      children: [
        _buildIOSItem(
          title: 'İki Faktörlü Doğrulama',
          icon: Icons.verified_user,
          iconColor: AppColors.successPrimary,
          trailingText: 'Aktif',
          isDark: isDark,
        ),
        _buildIOSItem(
          title: 'Aktif Oturumlar',
          icon: Icons.devices,
          iconColor: AppColors.brandPrimary,
          trailingText: '2 Cihaz',
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildOwnerModerationSection(bool isDark) {
    return _buildIOSGroup(
      title: 'ÜST KONTROLLER',
      isDark: isDark,
      children: [
        _buildIOSItem(
          title: 'Depo Varsayılanları',
          icon: Icons.folder_shared,
          iconColor: AppColors.warningPrimary,
          isDark: isDark,
        ),
        _buildIOSItem(
          title: 'Moderasyon Paneli',
          icon: Icons.gavel,
          iconColor: AppColors.brandPrimary,
          trailingWidget: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.errorPrimary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text('8', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _buildAccountActions(bool isDark) {
    return _buildIOSGroup(
      isDark: isDark,
      children: [
        _buildIOSItem(
          title: 'Çıkış Yap',
          icon: Icons.logout,
          iconColor: AppColors.n500,
          isDark: isDark,
          onTap: () {
            // Logout logic
          },
        ),
        _buildIOSItem(
          title: 'Hesabı Sil',
          icon: Icons.delete_forever,
          iconColor: AppColors.errorPrimary,
          isDark: isDark,
          onTap: () => _showDeleteConfirmationDialog(context),
        ),
      ],
    );
  }

  Widget _buildBottomSearch(bool isDark) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            decoration: BoxDecoration(
              color: (isDark ? AppColors.darkBackground : AppColors.n50).withOpacity(0.7),
              border: Border(
                top: BorderSide(color: isDark ? AppColors.white12 : AppColors.black12, width: 0.5),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2C2C2E) : AppColors.n200.withOpacity(0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: AppColors.lightSubtle, size: 20),
                  const SizedBox(width: 8),
                  Text('Ara', style: TextStyle(color: AppColors.lightSubtle, fontSize: 17)),
                  const Spacer(),
                  Icon(Icons.mic, color: AppColors.lightSubtle, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Hesabı Sil'),
        content: const Text('Hesabınızı silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Vazgeç'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              _handleDeleteAccount();
            },
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDeleteAccount() async {
    try {
      setState(() => _isDeleting = true);
      await _profileRepository.deleteAccount();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, AppRouter.auth, (route) => false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDeleting = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }
}









