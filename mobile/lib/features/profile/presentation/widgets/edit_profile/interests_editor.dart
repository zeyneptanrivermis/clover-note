import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../../auth/data/models/enum_model.dart';

class InterestsEditor extends StatelessWidget {
  final List<int> selectedInterests;
  final List<EnumModel> allInterests;
  final bool isDark;
  final Function(int) onRemove;
  final Function(List<int>) onAdd;
  final BoxDecoration? decoration;
  final EdgeInsetsGeometry padding;

  const InterestsEditor({
    super.key,
    required this.selectedInterests,
    required this.allInterests,
    required this.isDark,
    required this.onRemove,
    required this.onAdd,
    this.decoration,
    this.padding = const EdgeInsets.all(24),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: decoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader('İlgi Alanları', Icons.label, isDark),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...selectedInterests.map((interestId) {
                final interest = allInterests.firstWhere(
                  (i) => i.id == interestId,
                  orElse: () => EnumModel(id: interestId, name: "Unknown"),
                );
                return _buildInterestChip(interest.name, interest.id);
              }),
              _buildAddInterestChip(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardHeader(String title, IconData icon, bool isDark) {
    return Row(
      children: [
        Icon(icon, color: AppColors.lightPrimary, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: isDark ? AppColors.white : AppColors.lightHeading,
          ),
        ),
      ],
    );
  }

  Widget _buildInterestChip(String label, int id) {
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
            onTap: () => onRemove(id),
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

  Widget _buildAddInterestChip(BuildContext context) {
    return GestureDetector(
      onTap: () => _showAddInterestsDialog(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: isDark ? AppColors.lightBody : AppColors.lightBorder,
          ),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add,
              size: 14,
              color: AppColors.lightSubtle,
            ),
            const SizedBox(width: 6),
            Text(
              'Yeni Ekle',
              style: TextStyle(
                color: AppColors.lightSubtle,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddInterestsDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'İlgi Alanı Ekle',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: allInterests.map<Widget>((interest) {
                          final isSelected = selectedInterests.contains(interest.id);
                          return GestureDetector(
                            onTap: () {
                              setModalState(() {
                                if (isSelected) {
                                  selectedInterests.remove(interest.id);
                                } else {
                                  selectedInterests.add(interest.id);
                                }
                              });
                              // No need to call setState here, 
                              // we'll pass the list back on closing if needed, 
                              // or react via reference if list is passed directly.
                              // Actually, passing the list back is cleaner.
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.lightPrimary : AppColors.transparent,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.lightPrimary),
                              ),
                              child: Text(
                                interest.name,
                                style: TextStyle(
                                  color: isSelected ? AppColors.white : AppColors.lightPrimary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      onAdd(selectedInterests);
                      Navigator.pop(context);
                    },
                    child: const Text('Tamam'),
                  ),
                ],
              ),
            );
          }
        );
      },
    );
  }
}
