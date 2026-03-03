import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final TextEditingController _nameController = TextEditingController(
    text: 'Sarah Mitchell',
  );
  final TextEditingController _bioController = TextEditingController(
    text:
        'PhD Candidate focusing on Algebraic Topology. Sharing my weekly lecture notes and research summaries.',
  );

  String _selectedUniversity = 'Stanford University';
  String _selectedDepartment = 'Department of Mathematics';

  bool _isPublicProfile = true;
  bool _isActivityTimelineVisible = true;

  final List<String> _interestAreas = [
    'Algebraic Topology',
    'Calculus',
    'Linear Algebra',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: _buildAppBar(context, isDark),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          children: [
            _buildMainInfoCard(isDark),
            const SizedBox(height: 24),
            _buildInterestsCard(isDark),
            const SizedBox(height: 24),
            _buildPreferencesCard(isDark),
            const SizedBox(height: 24),
            _buildSecurityCard(isDark),
            const SizedBox(height: 24),
            _buildDangerZone(isDark),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, bool isDark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Center(
        child: TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'İptal',
            style: TextStyle(
              color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      leadingWidth: 80,
      title: Text(
        'Profili Düzenle',
        style: TextStyle(
          color: isDark ? Colors.white : AppColors.lightHeading,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
      centerTitle: true,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Kaydet',
            style: TextStyle(
              color: AppColors.lightPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildMainInfoCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(isDark),
      child: Column(
        children: [
          _buildAvatarPicker(isDark),
          const SizedBox(height: 24),
          _buildTextField('AD SOYAD', _nameController, isDark),
          const SizedBox(height: 20),
          _buildTextArea('BİYO', _bioController, isDark),
          const SizedBox(height: 20),
          _buildDropdown(
            'ÜNİVERSİTE',
            _selectedUniversity,
            [
              'Stanford University',
              'MIT',
              'Harvard University',
              'Oxford University',
            ],
            (val) => setState(() => _selectedUniversity = val!),
            isDark,
          ),
          const SizedBox(height: 20),
          _buildDropdown(
            'BÖLÜM',
            _selectedDepartment,
            [
              'Department of Mathematics',
              'Computer Science',
              'Physics',
              'Philosophy',
            ],
            (val) => setState(() => _selectedDepartment = val!),
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarPicker(bool isDark) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              height: 96,
              width: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.lightBody : Colors.white,
                  width: 4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                  ),
                ],
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuBWIuxplhesC19wbj1z44tQLRPKW5NyVbmab_LhaVEAtzj73h20JX5LBHAKk27KsAXV1Uy89oYDbyJxg-xw1auYqVSEjbW9GW-CudfwN1V1aWOsBP3sP2vO9mfkJccRqUNNZv2jddFPhsyiMBarqT_wLmNZPEMFy5LjiPylaMeTtge1nsSokNPTtIdRTec_IOhuB9OjHCnIv_bit9_Qr5odb91juN_QBv9VqLxEkzrLuJEo3fjBiBYJPIdReo0Mllum0J67vCUuRGA5',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.lightPrimary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.lightPrimary.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.photo_camera,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'AVATARI DEĞİŞTİR',
          style: TextStyle(
            color: AppColors.lightSubtle,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.lightSubtle,
              letterSpacing: 1,
            ),
          ),
        ),
        TextField(
          controller: controller,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDark
                ? AppColors.darkSurface
                : AppColors.lightBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark ? AppColors.lightBody : AppColors.lightBorder,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark ? AppColors.lightBody : AppColors.lightBorder,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.lightPrimary,
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextArea(
    String label,
    TextEditingController controller,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.lightSubtle,
              letterSpacing: 1,
            ),
          ),
        ),
        TextField(
          controller: controller,
          maxLines: 3,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDark
                ? AppColors.darkSurface
                : AppColors.lightBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark ? AppColors.lightBody : AppColors.lightBorder,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isDark ? AppColors.lightBody : AppColors.lightBorder,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.lightPrimary,
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.lightSubtle,
              letterSpacing: 1,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppColors.lightBody : AppColors.lightBorder,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.expand_more, color: AppColors.lightSubtle),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.lightHeading,
              ),
              dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
              onChanged: onChanged,
              items: items.map((String item) {
                return DropdownMenuItem<String>(value: item, child: Text(item));
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInterestsCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader('İlgi Alanları', Icons.label, isDark),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._interestAreas.map((area) => _buildInterestChip(area, isDark)),
              _buildAddInterestChip(isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInterestChip(String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.lightPrimary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.lightPrimary.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.lightPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() => _interestAreas.remove(label)),
            child: const Icon(
              Icons.close,
              size: 14,
              color: AppColors.lightPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddInterestChip(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: isDark ? AppColors.lightBody : AppColors.lightBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.add,
            size: 14,
            color: isDark ? AppColors.lightSubtle : AppColors.lightSubtle,
          ),
          const SizedBox(width: 6),
          Text(
            'Yeni Ekle',
            style: TextStyle(
              color: isDark ? AppColors.lightSubtle : AppColors.lightSubtle,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader('Tercihler', Icons.visibility, isDark),
          const SizedBox(height: 16),
          _buildPrefSwitchItem(
            'Açık Profil',
            'Başkalarının profil sayfanızı görmesine izin verin',
            _isPublicProfile,
            (v) => setState(() => _isPublicProfile = v),
            isDark,
          ),
          const Divider(height: 32),
          _buildPrefSwitchItem(
            'Aktivite Zaman Çizelgesi',
            'Öğrenme serinizi herkese açık olarak gösterin',
            _isActivityTimelineVisible,
            (v) => setState(() => _isActivityTimelineVisible = v),
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildPrefSwitchItem(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
    bool isDark,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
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
          activeColor: Colors.white,
          activeTrackColor: AppColors.lightPrimary,
        ),
      ],
    );
  }

  Widget _buildSecurityCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader('Güvenlik', Icons.lock_open, isDark),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark
                    ? AppColors.darkSurface
                    : AppColors.lightBackground,
                foregroundColor: isDark ? Colors.white : AppColors.lightHeading,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isDark ? AppColors.lightBody : AppColors.lightBorder,
                  ),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 16),
                    child: Text(
                      'Şifreyi Değiştir',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(right: 16),
                    child: Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: AppColors.lightSubtle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDangerZone(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2).withOpacity(isDark ? 0.05 : 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFEE2E2).withOpacity(isDark ? 0.2 : 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(
            'Tehlikeli Alan',
            Icons.warning,
            isDark,
            color: const Color(0xFFE11D48),
          ),
          const SizedBox(height: 16),
          const Text(
            'Hesabınızı ve tüm ilişkili verileri kalıcı olarak silin. Bu işlem geri alınamaz.',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFFE11D48),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE11D48),
                foregroundColor: Colors.white,
                elevation: 10,
                shadowColor: const Color(0xFFE11D48).withOpacity(0.3),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Hesabı Sil',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardHeader(
    String title,
    IconData icon,
    bool isDark, {
    Color color = AppColors.lightPrimary,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.lightHeading,
          ),
        ),
      ],
    );
  }

  BoxDecoration _cardDecoration(bool isDark) {
    return BoxDecoration(
      color: isDark ? AppColors.darkSurface.withOpacity(0.8) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: isDark ? AppColors.lightBody : AppColors.lightSurface,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.01),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}
