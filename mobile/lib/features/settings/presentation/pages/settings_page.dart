<<<<<<< Updated upstream
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
=======
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
>>>>>>> Stashed changes
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../../../core/theme/theme_manager.dart';
import '../../../../core/network/network.dart';
import '../../../../core/router/app_router.dart';
import '../../../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../../../features/profile/data/models/profile_model.dart';
import '../../../../features/profile/data/repositories/profile_repository.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import '../../../navigation/presentation/pages/main_wrapper.dart';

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

  bool get _isDarkMode => ThemeManager().isDarkMode;
  
  // Bildirim Tercihleri
  bool _socialNotifications = true;
  bool _communityActivity = true;
  bool _academicAlerts = false;

  // Profil Tercihleri
  bool _isPrivateProfile = false;
  bool _isActivityTimelineVisible = true;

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
        _isPrivateProfile = profile.isPrivate ?? false;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updatePrivacy(bool value) async {
    if (_profile == null) return;
    setState(() => _isPrivateProfile = value);
    try {
      await _profileRepository.updateProfile(
        ProfileModel(
          name: _profile?.name,
          surname: _profile?.surname,
          bio: _profile?.bio,
          universite: _profile?.universite,
          departman: _profile?.departman,
          interests: _profile?.interests,
          isPrivate: value,
        ),
      );
    } catch (e) {
      setState(() => _isPrivateProfile = !value);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gizlilik ayarı güncellenemedi.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

<<<<<<< Updated upstream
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
=======
    final bgColor = isDark ? AppColors.darkBackground : AppColors.n50;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.n0;
    final headingColor = isDark ? AppColors.darkHeading : AppColors.lightHeading;
    final subtleColor = isDark ? AppColors.darkSubtle : AppColors.lightSubtle;
    final dividerColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Material(
      color: bgColor,
      child: _isLoading
          ? Center(
              child: CircularProgressIndicator(color: AppColors.brandPrimary),
            )
          : CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                const SliverAppBarSpacer(),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20, top: 4, bottom: 12),
                    child: Text(
                      'Ayarlar',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: headingColor,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // ── Profil Kartı ──────────────────────────────
                        _card(
                          cardColor: cardColor,
                          dividerColor: dividerColor,
                          isDark: isDark,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            leading: CircleAvatar(
                              radius: 26,
                              backgroundColor: AppColors.brandPrimary.withOpacity(0.1),
                              backgroundImage:
                                  (_profile?.avatarUrl != null &&
                                          _profile!.avatarUrl!.isNotEmpty)
                                      ? NetworkImage(ApiEndpoints.getImageUrl(
                                          _profile!.avatarUrl))
                                      : null,
                              child: (_profile?.avatarUrl == null ||
                                      _profile!.avatarUrl!.isEmpty)
                                  ? Icon(Icons.person,
                                      size: 26,
                                      color: AppColors.brandPrimary)
                                  : null,
                            ),
                            title: Text(
                              (_profile?.name != null &&
                                      _profile!.name!.isNotEmpty)
                                  ? '${_profile!.name} ${_profile!.surname ?? ''}'
                                      .trim()
                                  : 'Kullanıcı',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: headingColor,
                              ),
                            ),
                            subtitle: Text(
                              _profile?.username != null
                                  ? '@${_profile!.username}'
                                  : 'Profil ve hesap ayarları',
                              style: TextStyle(
                                fontSize: 12,
                                color: subtleColor,
                              ),
                            ),
                            trailing: Icon(Icons.chevron_right,
                                color: AppColors.brandPrimary),
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const EditProfilePage()),
                              );
                              if (result == true) _loadProfile();
                            },
                          ),
                        ),

                        const SizedBox(height: 28),

                        // ── Görünüm ───────────────────────────────────
                        _sectionLabel('GÖRÜNÜM', subtleColor),
                        const SizedBox(height: 8),
                        _card(
                          cardColor: cardColor,
                          dividerColor: dividerColor,
                          isDark: isDark,
                          child: _tile(
                            isDark: isDark,
                            headingColor: headingColor,
                            icon: _isDarkMode
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            iconBg: _isDarkMode
                                ? AppColors.n700
                                : AppColors.warningPrimary,
                            title: 'Görünüm Modu',
                            trailing: CupertinoSlidingSegmentedControl<bool>(
                              groupValue: _isDarkMode,
                              thumbColor: AppColors.brandPrimary,
                              children: {
                                false: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: Text('Açık',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: !_isDarkMode
                                              ? AppColors.n0
                                              : headingColor)),
                                ),
                                true: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: Text('Koyu',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: _isDarkMode
                                              ? AppColors.n0
                                              : headingColor)),
                                ),
                              },
                              onValueChanged: (v) {
                                if (v != null) {
                                  ThemeManager().toggleTheme(v);
                                  setState(() {});
                                }
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),

                        // ── Tercihler ───────────────────────────────
                        _sectionLabel('TERCİHLER', subtleColor),
                        const SizedBox(height: 8),
                        _card(
                          cardColor: cardColor,
                          dividerColor: dividerColor,
                          isDark: isDark,
                          hasDividers: true,
                          child: Column(
                            children: [
                              _switchTile(
                                isDark: isDark,
                                headingColor: headingColor,
                                subtleColor: subtleColor,
                                icon: Icons.visibility_off_rounded,
                                iconBg: AppColors.n600,
                                title: 'Profilimi Gizle',
                                subtitle: 'Sadece onayladığın kişilerin paylaşımlarını görmesine izin ver',
                                value: _isPrivateProfile,
                                onChanged: _updatePrivacy,
                              ),
                              Divider(height: 1, indent: 56, color: dividerColor),
                              _switchTile(
                                isDark: isDark,
                                headingColor: headingColor,
                                subtleColor: subtleColor,
                                icon: Icons.timeline_rounded,
                                iconBg: AppColors.brandPrimary,
                                title: 'Aktivite Zaman Çizelgesi',
                                subtitle: 'Öğrenme serinizi herkese açık olarak gösterin',
                                value: _isActivityTimelineVisible,
                                onChanged: (v) =>
                                    setState(() => _isActivityTimelineVisible = v),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // ── Bildirimler ───────────────────────────────
                        _sectionLabel('BİLDİRİMLER', subtleColor),
                        const SizedBox(height: 8),
                        _card(
                          cardColor: cardColor,
                          dividerColor: dividerColor,
                          isDark: isDark,
                          hasDividers: true,
                          child: Column(
                            children: [
                              _switchTile(
                                isDark: isDark,
                                headingColor: headingColor,
                                subtleColor: subtleColor,
                                icon: Icons.favorite_rounded,
                                iconBg: AppColors.errorPrimary,
                                title: 'Sosyal Etkileşimler',
                                subtitle: 'Beğeniler, takipler, yorumlar',
                                value: _socialNotifications,
                                onChanged: (v) =>
                                    setState(() => _socialNotifications = v),
                              ),
                              Divider(height: 1, indent: 56, color: dividerColor),
                              _switchTile(
                                isDark: isDark,
                                headingColor: headingColor,
                                subtleColor: subtleColor,
                                icon: Icons.groups_rounded,
                                iconBg: AppColors.brandPrimary,
                                title: 'Topluluk Aktivitesi',
                                subtitle: 'Grup güncellemeleri, yeni notlar',
                                value: _communityActivity,
                                onChanged: (v) =>
                                    setState(() => _communityActivity = v),
                              ),
                              Divider(height: 1, indent: 56, color: dividerColor),
                              _switchTile(
                                isDark: isDark,
                                headingColor: headingColor,
                                subtleColor: subtleColor,
                                icon: Icons.school_rounded,
                                iconBg: AppColors.warningPrimary,
                                title: 'Akademik Uyarılar',
                                subtitle: 'Son teslim tarihleri, sınavlar',
                                value: _academicAlerts,
                                onChanged: (v) =>
                                    setState(() => _academicAlerts = v),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // ── Hesap ──────────────────────────────────────
                        _sectionLabel('HESAP', subtleColor),
                        const SizedBox(height: 8),
                        _card(
                          cardColor: cardColor,
                          dividerColor: dividerColor,
                          isDark: isDark,
                          hasDividers: true,
                          child: Column(
                            children: [
                              _tile(
                                isDark: isDark,
                                headingColor: headingColor,
                                icon: Icons.logout_rounded,
                                iconBg: AppColors.warningPrimary,
                                title: 'Çıkış Yap',
                                titleColor: AppColors.warningPrimary,
                                onTap: () => _showLogoutDialog(context),
                              ),
                              Divider(height: 1, indent: 56, color: dividerColor),
                              _tile(
                                isDark: isDark,
                                headingColor: headingColor,
                                icon: Icons.delete_forever_rounded,
                                iconBg: AppColors.errorPrimary,
                                title: 'Hesabı Sil',
                                titleColor: AppColors.errorPrimary,
                                onTap: () =>
                                    _showDeleteConfirmationDialog(context),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // ─── Bileşenler ──────────────────────────────────────────

  Widget _sectionLabel(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 0),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.8,
        ),
>>>>>>> Stashed changes
      ),
    );
  }

<<<<<<< Updated upstream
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
=======
  Widget _card({
    required Color cardColor,
    required Color dividerColor,
    required bool isDark,
    required Widget child,
    bool hasDividers = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder.withOpacity(0.5)
              : AppColors.lightBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _tile({
    required bool isDark,
    required Color headingColor,
    required IconData icon,
    required Color iconBg,
    required String title,
    Color? titleColor,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.n0, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: titleColor ?? headingColor,
        ),
      ),
      trailing: trailing ??
          Icon(
            Icons.chevron_right,
            color: AppColors.brandPrimary.withOpacity(0.6),
          ),
      onTap: onTap,
    );
  }

  Widget _switchTile({
    required bool isDark,
    required Color headingColor,
    required Color subtleColor,
    required IconData icon,
    required Color iconBg,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.n0, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: headingColor,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: subtleColor),
            )
          : null,
      trailing: CupertinoSwitch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.brandPrimary,
      ),
    );
  }

  // ─── Diyaloglar ────────────────────────────────────────────

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Çıkış Yap',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
            'Oturumunuzu kapatmak istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('İptal',
                style: TextStyle(color: AppColors.lightSubtle)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final token = await DioClient.instance.storage
                    .read('refresh_token');
                if (token != null) {
                  await DioClient.instance.dio.post(
                    ApiEndpoints.logout,
                    data: '"$token"',
                  );
                }
              } catch (_) {}
              await DioClient.instance.storage.clearAll();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRouter.auth, (_) => false);
              }
            },
            child: Text('Çıkış Yap',
                style: TextStyle(
                    color: AppColors.warningPrimary,
                    fontWeight: FontWeight.w700)),
          ),
        ],
>>>>>>> Stashed changes
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
<<<<<<< Updated upstream
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Hesabı Sil'),
        content: const Text('Hesabınızı silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.'),
=======
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hesabı Sil',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
            'Hesabınızı silmek istediğinizden emin misiniz?\nBu işlem geri alınamaz.'),
>>>>>>> Stashed changes
        actions: [
          CupertinoDialogAction(
            child: const Text('Vazgeç'),
            onPressed: () => Navigator.pop(context),
<<<<<<< Updated upstream
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              _handleDeleteAccount();
            },
            child: const Text('Sil'),
=======
            child: Text('Vazgeç',
                style: TextStyle(color: AppColors.lightSubtle)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await DioClient.instance.dio
                    .delete(ApiEndpoints.deleteUser);
                await DioClient.instance.storage.clearAll();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRouter.auth, (_) => false);
                }
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Hesap silinemedi.')),
                  );
                }
              }
            },
            child: Text('Sil',
                style: TextStyle(
                    color: AppColors.errorPrimary,
                    fontWeight: FontWeight.w700)),
>>>>>>> Stashed changes
          ),
        ],
      ),
    );
  }
<<<<<<< Updated upstream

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
=======
>>>>>>> Stashed changes
}
