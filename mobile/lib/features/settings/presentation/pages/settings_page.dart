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
      backgroundColor: isDark
          ? AppColors.lightHeading
          : AppColors.lightBackground,
      appBar: _buildAppBar(context, isDark),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildProfileSection(isDark),
            const SizedBox(height: 32),
            _buildAppearanceSection(isDark),
            const SizedBox(height: 32),
            _buildNotificationSection(isDark),
            const SizedBox(height: 32),
            _buildSecuritySection(isDark),
            const SizedBox(height: 32),
            _buildOwnerModerationSection(isDark),
            const SizedBox(height: 32),
            _buildAccountActions(isDark),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, bool isDark) {
    return AppBar(
      backgroundColor:
          (isDark ? AppColors.lightHeading : AppColors.lightBackground)
              .withOpacity(0.8),
      elevation: 0,
      scrolledUnderElevation: 2,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.n0,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.n950.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: isDark ? AppColors.n0 : AppColors.lightHeading,
            ),
          ),
        ),
      ),
      centerTitle: true,
      title: Column(
        children: [
          Text(
            'Ayarlar',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.n0 : AppColors.lightHeading,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.successPrimary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'OTOMATÄ°K KAYIT',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lightSubtle,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.n0,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.lightBody : AppColors.lightSurface,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.n950.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.lightPrimary.withOpacity(0.2),
                    width: 2,
                  ),
                ),
                child: CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.lightSurface,
                  backgroundImage: (_profile?.avatarUrl != null && _profile!.avatarUrl!.isNotEmpty)
                      ? NetworkImage(_profile!.avatarUrl!)
                      : null,
                  child: (_profile?.avatarUrl == null || _profile!.avatarUrl!.isEmpty)
                      ? const Icon(Icons.person, size: 32, color: AppColors.lightSubtle)
                      : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _profile?.name != null && _profile!.name!.isNotEmpty
                              ? '${_profile!.name} ${_profile!.surname ?? ''}'
                              : 'Zeynep TanrÄ±vermiÅŸ',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warningSoft,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: AppColors.warningPrimary.withOpacity(0.5)),
                          ),
                          child: Text(
                            'SAHÄ°BÄ°',
                            style: TextStyle(
                              color: AppColors.warningPrimary,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _profile?.bio ?? 'Akademik notlarÄ±mÄ± paylaÅŸÄ±yorum.',
                      style: const TextStyle(
                        color: AppColors.lightSubtle,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _profile?.universityName ?? 'Bilgisayar MÃ¼hendisliÄŸi',
                      style: const TextStyle(
                        color: AppColors.lightSubtle,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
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
            child: ElevatedButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditProfilePage(),
                  ),
                );
                if (result == true) {
                  _loadProfile();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lightPrimary.withOpacity(0.05),
                foregroundColor: AppColors.lightPrimary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: AppColors.lightPrimary.withOpacity(0.1),
                  ),
                ),
              ),
              child: const Text(
                'Profil DetaylarÄ±nÄ± DÃ¼zenle',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppearanceSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('GÃ¶rÃ¼nÃ¼m'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.lightBody.withOpacity(0.5)
                : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _buildSegmentItem('AydÄ±nlÄ±k', Icons.light_mode, !isDarkMode, () {
                ThemeManager().toggleTheme(false);
                setState(() {});
              }),
              _buildSegmentItem('KaranlÄ±k', Icons.dark_mode, isDarkMode, () {
                ThemeManager().toggleTheme(true);
                setState(() {});
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSegmentItem(
    String label,
    IconData icon,
    bool active,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.n0 : AppColors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.n950.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: active ? AppColors.lightPrimary : AppColors.lightSubtle,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: active
                      ? AppColors.lightPrimary
                      : AppColors.lightSubtle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Bildirim Tercihleri'),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.lightBody : AppColors.lightSurface,
            ),
          ),
          child: Column(
            children: [
              _buildSwitchItem(
                'Sosyal EtkileÅŸimler',
                'BeÄŸeniler, yorumlar ve bahsetmeler',
                socialNotifications,
                (v) => setState(() => socialNotifications = v),
              ),
              const Divider(height: 1),
              _buildSwitchItem(
                'Topluluk Aktivitesi',
                'KatÄ±lÄ±nan Ã§alÄ±ÅŸma gruplarÄ±ndan gÃ¼ncellemeler',
                communityActivity,
                (v) => setState(() => communityActivity = v),
              ),
              const Divider(height: 1),
              _buildSwitchItem(
                'Akademik UyarÄ±lar',
                'Son teslim tarihleri ve paylaÅŸÄ±lan ders notlarÄ±',
                academicAlerts,
                (v) => setState(() => academicAlerts = v),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchItem(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.lightSubtle,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.n0,
            activeTrackColor: AppColors.lightPrimary,
          ),
        ],
      ),
    );
  }

  Widget _buildSecuritySection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('GÃ¼venlik'),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.lightBody : AppColors.lightSurface,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSimpleItem(
                'Ä°ki FaktÃ¶rlÃ¼ DoÄŸrulama',
                icon: Icons.verified_user,
                iconColor: AppColors.successPrimary,
                iconBg: AppColors.successSoft,
                suffix: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successSoft,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'AKTÄ°F',
                    style: TextStyle(
                      color: AppColors.successPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AKTÄ°F OTURUMLAR',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.lightSubtle,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSessionItem(
                      Icons.smartphone,
                      'iPhone 15 Pro',
                      'London, UK â€¢ Mevcut Oturum',
                    ),
                    const SizedBox(height: 16),
                    _buildSessionItem(
                      Icons.laptop_mac,
                      'MacBook Air M2',
                      'London, UK â€¢ 2 saat Ã¶nce',
                      canRevoke: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSessionItem(
    IconData icon,
    String title,
    String subtitle, {
    bool canRevoke = false,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.lightSubtle, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.lightSubtle,
                ),
              ),
            ],
          ),
        ),
        if (canRevoke)
          TextButton(
            onPressed: () {},
            child: Text(
              'KALDIR',
              style: TextStyle(
                color: AppColors.errorPrimary,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildOwnerModerationSection(bool isDark) {
    return Column(
      children: [
        _buildSectionHeader('Sahip Kontrolleri'),
        const SizedBox(height: 12),
        _buildActionCard(
          'Depo VarsayÄ±lanlarÄ±',
          Icons.folder_shared,
          AppColors.warningPrimary,
          AppColors.warningSoft,
          isDark,
        ),
        const SizedBox(height: 32),
        _buildSectionHeader('Moderasyon'),
        const SizedBox(height: 12),
        _buildActionCard(
          'Moderasyon Paneli',
          Icons.gavel,
          AppColors.brandPrimary,
          AppColors.brandPrimary.withOpacity(0.1),
          isDark,
          badge: '8',
        ),
      ],
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    Color bg,
    bool isDark, {
    String? badge,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.n0,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.lightBody : AppColors.lightSurface,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badge != null)
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.errorPrimary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  badge,
                  style: TextStyle(
                    color: AppColors.n0,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: AppColors.lightSubtle),
          ],
        ),
        onTap: () {},
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildAccountActions(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.errorSoft.withOpacity(isDark ? 0.05 : 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.errorSoft.withOpacity(isDark ? 0.2 : 0.5),
        ),
      ),
      child: Column(
        children: [
          _buildActionItem('Ã‡Ä±kÄ±ÅŸ Yap', Icons.logout, isDark, showDivider: true),
          _buildActionItem(
            'HesabÄ± Sil', 
            Icons.delete_forever, 
            isDark,
            onTap: () => _showDeleteConfirmationDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(
    String title,
    IconData icon,
    bool isDark, {
    bool showDivider = false,
    VoidCallback? onTap,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: AppColors.errorPrimary, size: 20),
          title: Text(
            title,
            style: TextStyle(
              color: AppColors.errorPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          onTap: onTap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: AppColors.errorSoft.withOpacity(isDark ? 0.2 : 0.5),
          ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.lightSubtle,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildSimpleItem(
    String title, {
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    Widget? suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          if (suffix != null) suffix,
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'HesabÄ± Sil',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'HesabÄ±nÄ±zÄ± silmek istediÄŸinizden emin misiniz? Bu iÅŸlem geri alÄ±namaz ve tÃ¼m verileriniz kalÄ±cÄ± olarak silinecektir.',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'VAZGEÃ‡',
              style: TextStyle(
                color: AppColors.lightSubtle,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Dialogu kapat
              _handleDeleteAccount();
            },
            child: Text(
              'SÄ°L',
              style: TextStyle(
                color: AppColors.errorPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDeleteAccount() async {
    try {
      setState(() => _isLoading = true);
      
      final message = await _profileRepository.deleteAccount();
      
      if (mounted) {
        // BaÅŸarÄ± mesajÄ± gÃ¶ster
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.successPrimary,
            behavior: SnackBarBehavior.floating,
          ),
        );

        // Auth sayfasÄ±na yÃ¶nlendir ve geÃ§miÅŸi sil
        Navigator.pushNamedAndRemoveUntil(context, AppRouter.auth, (route) => false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: AppColors.errorPrimary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}









