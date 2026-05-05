import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../domain/entities/community_entity.dart';
import 'package:mobile/core/enums/visibility_type.dart';
import 'package:mobile/features/community/presentation/providers/community_provider.dart';
import '../../domain/usecases/update_community_rules_usecase.dart';
import 'community_members_page.dart';
import 'package:mobile/shared/ui/widgets/clover_alert.dart';

class CommunityManagementPage extends ConsumerStatefulWidget {
  final String communityId;
  final CommunityEntity community;

  const CommunityManagementPage({
    super.key,
    required this.communityId,
    required this.community,
  });

  @override
  ConsumerState<CommunityManagementPage> createState() =>
      _CommunityManagementPageState();
}


class _CommunityManagementPageState extends ConsumerState<CommunityManagementPage> {
  int _currentTabIndex = 0;

  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late int _selectedVisibility;
  bool _isSaving = false;

  // Rules state
  final List<_RuleEntry> _rules = [];
  bool _rulesSaving = false;

  static const _visibilityLabels = {
    1: 'Public',
    2: 'Private',
    3: 'Shared',
  };

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.community.name);
    _descController = TextEditingController(text: widget.community.description);
    _selectedVisibility = _visibilityValue(widget.community.visibility);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRules());
  }

  void _loadRules() {
    final existing = ref.read(communityProvider).rules;
    setState(() {
      _rules.clear();
      for (final r in existing) {
        _rules.add(_RuleEntry(
          nameCtrl: TextEditingController(text: r.ruleName),
          descCtrl: TextEditingController(text: r.ruleDescription),
        ));
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    for (final r in _rules) {
      r.nameCtrl.dispose();
      r.descCtrl.dispose();
    }
    super.dispose();
  }

  int _visibilityValue(String visibility) {
    switch (visibility.toLowerCase()) {
      case 'public':
        return VisibilityType.public.value;
      case 'private':
        return VisibilityType.private.value;
      case 'shared':
        return VisibilityType.shared.value;
      default:
        return VisibilityType.public.value;
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    final success = await ref.read(communityProvider.notifier).updateCommunity(
      id: widget.communityId,
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      visibility: _selectedVisibility,
    );
    if (mounted) {
      CloverAlert.show(
        context,
        title: success ? 'Başarılı' : 'Hata',
        message: success ? 'Topluluk güncellendi.' : 'Güncelleme başarısız.',
        type: success ? CloverAlertType.success : CloverAlertType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: isDark ? AppColors.n0 : AppColors.n950),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'TOPLULUK YÖNETİMİ',
          style: GoogleFonts.lexend(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: isDark ? AppColors.n0 : AppColors.n950,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: CustomTabSwitcher(
              tabs: const ['Üyeler', 'Ayarlar', 'Kurallar'],
              onTabChanged: (index) => setState(() => _currentTabIndex = index),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(child: _currentTabIndex == 0
              ? _buildMembersTab(isDark)
              : _currentTabIndex == 1
                  ? _buildSettingsTab(isDark)
                  : _buildRulesTab(isDark)),
        ],
      ),
    );
  }

  Widget _buildMembersTab(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people_outline, size: 64,
                color: isDark ? AppColors.white38 : AppColors.black38),
            const SizedBox(height: 16),
            Text('Üye yönetimi için ayrı sayfayı kullanın.',
                textAlign: TextAlign.center,
                style: GoogleFonts.lexend(
                    fontSize: 14,
                    color: isDark ? AppColors.white38 : AppColors.black38)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      CommunityMembersPage(communityId: widget.communityId),
                ),
              ),
              icon: const Icon(Icons.people),
              label: const Text('Üyeleri Yönet'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandPrimary,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        _sectionHeader('TOPLULUK BİLGİLERİ', isDark),
        _inputField('Topluluk Adı', _nameController, isDark),
        const SizedBox(height: 12),
        _inputField('Açıklama', _descController, isDark, maxLines: 3),
        const SizedBox(height: 24),
        _sectionHeader('GÖRÜNÜRLÜK', isDark),
        ..._visibilityLabels.entries.map((e) => _visibilityTile(
              e.key,
              e.value,
              isDark,
            )),
        const SizedBox(height: 32),
        _isSaving
            ? const Center(child: CircularProgressIndicator())
            : ElevatedButton(
                onPressed: _saveSettings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: Text('Kaydet',
                    style: GoogleFonts.lexend(fontWeight: FontWeight.bold)),
              ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _sectionHeader(String title, bool isDark) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          title,
          style: GoogleFonts.lexend(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
            color: isDark ? AppColors.white38 : AppColors.black38,
          ),
        ),
      );

  Widget _inputField(String label, TextEditingController ctrl, bool isDark,
      {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: GoogleFonts.lexend(
          color: isDark ? AppColors.white : AppColors.black),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.lexend(
            color: isDark ? AppColors.white38 : AppColors.black38),
        filled: true,
        fillColor: isDark
            ? AppColors.white.withOpacity(0.04)
            : AppColors.black.withOpacity(0.03),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.brandPrimary),
        ),
      ),
    );
  }

  Widget _buildRulesTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        _sectionHeader('TOPLULUK KURALLARI (maks. 5)', isDark),
        ..._rules.asMap().entries.map((e) => _buildRuleCard(e.key, e.value, isDark)),
        if (_rules.length < 5)
          GestureDetector(
            onTap: () => setState(() => _rules.add(_RuleEntry(
              nameCtrl: TextEditingController(),
              descCtrl: TextEditingController(),
            ))),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.brandPrimary.withOpacity(0.3),
                  style: BorderStyle.solid,
                ),
                color: AppColors.brandPrimary.withOpacity(0.05),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_circle_outline, color: AppColors.brandPrimary, size: 18),
                  SizedBox(width: 8),
                  Text('Kural Ekle', style: TextStyle(color: AppColors.brandPrimary, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        const SizedBox(height: 24),
        _rulesSaving
            ? const Center(child: CircularProgressIndicator(color: AppColors.brandPrimary))
            : ElevatedButton(
                onPressed: _saveRules,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: Text('Kuralları Kaydet', style: GoogleFonts.lexend(fontWeight: FontWeight.bold)),
              ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildRuleCard(int index, _RuleEntry entry, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.white.withOpacity(0.04) : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.white.withOpacity(0.06) : AppColors.black.withOpacity(0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.brandPrimary),
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() {
                  entry.nameCtrl.dispose();
                  entry.descCtrl.dispose();
                  _rules.removeAt(index);
                }),
                child: Icon(Icons.close, size: 18, color: isDark ? AppColors.white38 : AppColors.black38),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _inputField('Kural başlığı', entry.nameCtrl, isDark),
          const SizedBox(height: 8),
          _inputField('Açıklama', entry.descCtrl, isDark, maxLines: 2),
        ],
      ),
    );
  }

  Future<void> _saveRules() async {
    for (final r in _rules) {
      if (r.nameCtrl.text.trim().length < 3) {
        CloverAlert.show(
          context,
          title: 'Uyarı',
          message: 'Kural başlığı en az 3 karakter olmalı.',
          type: CloverAlertType.warning,
        );
        return;
      }
      if (r.descCtrl.text.trim().length < 10) {
        CloverAlert.show(
          context,
          title: 'Uyarı',
          message: 'Açıklama en az 10 karakter olmalı.',
          type: CloverAlertType.warning,
        );
        return;
      }
    }
    setState(() => _rulesSaving = true);
    final requests = _rules.map((r) => UpdateCommunityRuleRequest(
      ruleName: r.nameCtrl.text.trim(),
      ruleDescription: r.descCtrl.text.trim(),
    )).toList();
    final success = await ref.read(communityProvider.notifier).updateRules(widget.communityId, requests);
    if (mounted) {
      CloverAlert.show(
        context,
        title: success ? 'Başarılı' : 'Hata',
        message: success ? 'Kurallar güncellendi.' : 'Güncelleme başarısız.',
        type: success ? CloverAlertType.success : CloverAlertType.error,
      );
    }
  }

  Widget _visibilityTile(int index, String label, bool isDark) {
    final selected = _selectedVisibility == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedVisibility = index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.brandPrimary.withOpacity(0.1)
              : (isDark
                  ? AppColors.white.withOpacity(0.03)
                  : AppColors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.brandPrimary.withOpacity(0.4)
                : (isDark
                    ? AppColors.white.withOpacity(0.06)
                    : AppColors.black.withOpacity(0.06)),
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected
                  ? AppColors.brandPrimary
                  : (isDark ? AppColors.white38 : AppColors.black38),
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.lexend(
                fontSize: 14,
                fontWeight:
                    selected ? FontWeight.bold : FontWeight.normal,
                color: selected
                    ? AppColors.brandPrimary
                    : (isDark ? AppColors.white : AppColors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RuleEntry {
  final TextEditingController nameCtrl;
  final TextEditingController descCtrl;
  _RuleEntry({required this.nameCtrl, required this.descCtrl});
}
