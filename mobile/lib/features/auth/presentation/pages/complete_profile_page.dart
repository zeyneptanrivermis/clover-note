import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../shared/ui/components/app_text_field.dart';
import '../../../../shared/ui/components/app_button.dart';
import '../../../../shared/ui/components/app_dropdown.dart';
import '../../../../shared/ui/components/avatar_picker.dart';
import '../../../../shared/ui/components/app_chip_input.dart';
import '../../../../core/theme/app_colors.dart';
import '../models/auth_request_models.dart';
import '../repositories/auth_repository.dart';
import '../../../../core/network/interceptors/error_interceptor.dart';

class CompleteProfilePage extends StatefulWidget {
  const CompleteProfilePage({super.key});

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _departmentController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  
  int? _selectedUniversityId;
  int? _selectedDepartmentId;
  int? _selectedGrade;

  final Map<String, int> _universityMap = {
    'Boğaziçi Üniversitesi': 1,
    'Orta Doğu Teknik Üniversitesi': 2,
    'İstanbul Teknik Üniversitesi': 3,
    'Hacettepe Üniversitesi': 4,
    'Ankara Üniversitesi': 5,
    'İstanbul Üniversitesi': 6,
    'Gazi Üniversitesi': 7,
    'Yıldız Teknik Üniversitesi': 8,
    'Koç Üniversitesi': 12,
    'Sabancı Üniversitesi': 13,
    'Bilkent Üniversitesi': 14,
    'Diğer': 31,
  };

  final Map<String, int> _departmentMap = {
    'Bilgisayar Mühendisliği': 1,
    'Yazılım Mühendisliği': 2,
    'Elektrik-Elektronik Mühendisliği': 3,
    'Endüstri Mühendisliği': 5,
    'Matematik': 10,
    'Veri Bilimi': 14,
    'Yapay Zeka Mühendisliği': 15,
    'İşletme': 21,
    'Psikoloji': 25,
    'Hukuk': 28,
    'Tıp': 29,
    'Diğer': 31,
  };

  final List<String> _selectedInterests = [
    'Calculus',
    'Python',
    'Flutter',
    'AI',
  ];

  XFile? _pickedImage;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill some data if needed
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _pickedImage = image;
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Profil Fotoğrafı Seç',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2421),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildSourceItem(
                    icon: Icons.camera_alt_rounded,
                    label: 'Kamera',
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                  _buildSourceItem(
                    icon: Icons.photo_library_rounded,
                    label: 'Galeri',
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSourceItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF6F9F6F).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF6F9F6F), size: 32),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4B524C),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _departmentController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  final AuthRepository _authRepository = AuthRepository();

  void _handleCompleteProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      String? avatarUrl;
      if (_pickedImage != null) {
        avatarUrl = await _authRepository.uploadAvatar(_pickedImage!.path);
      }
      
      await _authRepository.updateProfile(
        bio: _bioController.text,
        universite: _selectedUniversityId,
        departman: _selectedDepartmentId,
        avatarUrl: avatarUrl,
      );

      if (mounted) {
        _showSuccessAnimation();
      }
    } catch (e) {
      if (mounted) {
        final message = e is ApiException ? e.message : 'Bir hata oluştu.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.statusError,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSuccessAnimation() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF6F9F6F),
                size: 80,
              ),
              const SizedBox(height: 24),
              const Text(
                'Hoş Geldin!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2421),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Profilin başarıyla oluşturuldu. Akademik yolculuğun başlıyor.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFF8A918C),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              AppButton(
                text: 'Hadi Başlayalım',
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const SizedBox(width: 48),
        title: const Text(
          'CloverNote',
          style: TextStyle(
            color: Color(0xFF6F9F6F),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Profili Tamamla',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2421),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Akademik yolculuğuna başlamadan önce seni biraz tanıyalım.',
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF8A918C),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 32),
            
            // Avatar Picker
            AvatarPicker(
              localPath: _pickedImage?.path,
              onTap: _showImageSourceDialog,
            ),
            
            const SizedBox(height: 48),
            
            // University
            AppDropdown<int>(
              label: 'Üniversite',
              hintText: 'Üniversite Seçiniz',
              value: _selectedUniversityId,
              items: _universityMap.entries.map((uni) {
                return DropdownMenuItem(
                  value: uni.value,
                  child: Text(uni.key),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedUniversityId = value;
                });
              },
            ),
            
            const SizedBox(height: 24),
            
            // Department
            AppDropdown<int>(
              label: 'Bölüm',
              hintText: 'Bölüm Seçiniz',
              value: _selectedDepartmentId,
              items: _departmentMap.entries.map((dept) {
                return DropdownMenuItem(
                  value: dept.value,
                  child: Text(dept.key),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDepartmentId = value;
                });
              },
            ),

            const SizedBox(height: 24),

            // Grade (Sınıf) Selection
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Sınıf',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF4B524C),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 12,
              children: [
                _buildGradeChip(label: 'Hazırlık', id: 0),
                _buildGradeChip(label: '1', id: 1),
                _buildGradeChip(label: '2', id: 2),
                _buildGradeChip(label: '3', id: 3),
                _buildGradeChip(label: '4', id: 4),
                _buildGradeChip(label: 'Lisansüstü', id: 5),
              ],
            ),

            const SizedBox(height: 32),
            
            // Bio
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hakkında (Biyografi)',
                  style: TextStyle(
                    color: Color(0xFF4B524C),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _bioController,
                  maxLines: 4,
                  maxLength: 150,
                  style: const TextStyle(color: Color(0xFF1F2421), fontSize: 16),
                  decoration: InputDecoration(
                    hintText: 'Kendinden kısaca bahset...',
                    hintStyle: const TextStyle(color: Color(0xFFB7BDB7), fontSize: 15),
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.all(20),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Interest Areas
            AppChipInput(
              label: 'İlgi Alanları',
              selectedTags: _selectedInterests,
              onAddMore: () {
                // Pre-defined random tags for demo
                setState(() {
                  _selectedInterests.add('Algoritmalar');
                });
              },
            ),
            
            const SizedBox(height: 64),
            
            // Devam Et Button
            AppButton(
              text: 'Yolculuğa Başla',
              onPressed: _handleCompleteProfile,
              isLoading: _isLoading,
            ),
            
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildGradeChip({required String label, required int id}) {
    final bool isSelected = _selectedGrade == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedGrade = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6F9F6F) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFF6F9F6F) : const Color(0xFFF3F4F6),
            width: 1.5,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: const Color(0xFF6F9F6F).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ] : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF8A918C),
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
