import 'package:flutter/material.dart';
import '../../../../shared/ui/components/app_text_field.dart';
import '../../../../shared/ui/components/app_button.dart';
import '../../../../shared/ui/components/app_dropdown.dart';
import '../../../../shared/ui/components/avatar_picker.dart';
import '../../../../shared/ui/components/app_chip_input.dart';
import '../../../../core/theme/app_colors.dart';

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
  
  String? _selectedUniversity;
  final List<String> _universities = [
    'Stanford University',
    'MIT',
    'Harvard University',
    'University of Oxford',
    'Cambridge University'
  ];

  final List<String> _selectedInterests = [
    'Machine Learning',
    'UI Design', 
    'Microeconomics',
    'Algorithms'
  ];

  bool _isLoading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _departmentController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _handleCompleteProfile() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate network request
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      // TODO: Navigate to Home Dashboard
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile Completed!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDarkPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const SizedBox(),
        centerTitle: true,
        actions: const [SizedBox(width: 48)], // Balance the leading icon
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Complete Your Profile',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Personalize your profile to connect with classmates and discover relevant notes.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            
            // Avatar Picker
            AvatarPicker(
              onTap: () {
                // TODO: Implement image picker
                print('Pick image');
              },
            ),
            
            const SizedBox(height: 32),
            
            // Full Name
            AppTextField(
              label: 'Full Name',
              hintText: 'e.g. Jane Doe',
              controller: _fullNameController,
              prefixIcon: const Icon(Icons.person, color: AppColors.textSecondary, size: 20),
            ),
            
            const SizedBox(height: 16),
            
            // University Email
            AppTextField(
              label: 'University Email',
              hintText: 'jane.doe@university.edu',
              controller: _emailController,
              prefixIcon: const Icon(Icons.school, color: AppColors.textSecondary, size: 20),
              keyboardType: TextInputType.emailAddress,
            ),
            
            const SizedBox(height: 16),
            
            // University Dropdown
            AppDropdown<String>(
              label: 'University',
              hintText: 'Select your university',
              value: _selectedUniversity,
              items: _universities.map((uni) {
                return DropdownMenuItem(
                  value: uni,
                  child: Text(uni),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedUniversity = value;
                });
              },
              prefixIcon: const Icon(Icons.account_balance, color: AppColors.textSecondary, size: 20),
            ),
            
            const SizedBox(height: 16),
            
            // Department
            AppTextField(
              label: 'Department',
              hintText: 'e.g. Computer Science',
              controller: _departmentController,
              prefixIcon: const Icon(Icons.science, color: AppColors.textSecondary, size: 20),
            ),
            
            const SizedBox(height: 16),
            
            // Bio
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bio',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _bioController,
                  maxLines: 3,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: 'Tell us about your academic goals...',
                    hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                    filled: true,
                    fillColor: AppColors.bgDarkSecondary,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 40), // Align icon to top
                      child: Icon(Icons.edit_note, color: AppColors.textSecondary, size: 20),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryBlue)),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Interest Areas
            AppChipInput(
              label: 'Interest Areas',
              selectedTags: _selectedInterests,
              onAddMore: () {
                // TODO: Implement add tag logic
                print('Add more interests');
              },
            ),
            
            const SizedBox(height: 40),
            
            // Get Started Button
            AppButton(
              text: 'Get Started',
              onPressed: _handleCompleteProfile,
              isLoading: _isLoading,
            ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
