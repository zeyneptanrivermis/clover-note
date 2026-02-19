import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class RepoCard extends StatelessWidget {
  final String title;
  final bool isPrivate;
  final bool isShared;
  final bool isArchived;
  final int noteCount;
  final List<String> collaborators; // URLs or Initials
  final Color? folderColor;

  const RepoCard({
    super.key,
    required this.title,
    this.isPrivate = true,
    this.isShared = false,
    this.isArchived = false,
    required this.noteCount,
    this.collaborators = const [],
    this.folderColor,
  });

  @override
  Widget build(BuildContext context) {
    Color iconColor = folderColor ?? AppColors.primaryBlue;
    if (isShared) iconColor = AppColors.statusSuccess; // Greenish
    if (isArchived) iconColor = AppColors.textSecondary;

    String subtitle = 'Gizli Depo';
    IconData statusIcon = Icons.lock;
    
    if (isShared) {
      subtitle = 'Paylaşılan Depo';
      statusIcon = Icons.public; // Or globe
    } else if (isArchived) {
      subtitle = 'Arşivlendi';
      statusIcon = Icons.archive;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgDarkSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Folder Icon
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.bgDarkPrimary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.folder, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),
              
              // Title & Status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(statusIcon, size: 12, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // More Menu
              const Icon(Icons.more_vert, color: AppColors.textSecondary),
            ],
          ),
          const SizedBox(height: 16),
          
          // Footer: Collaborators & Count
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Collaborators Stack
              Row(
                children: [
                  for (int i = 0; i < collaborators.length && i < 3; i++)
                    Align(
                      widthFactor: 0.7,
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.bgDarkSecondary,
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: AppColors.primaryBlue,
                          backgroundImage: NetworkImage(collaborators[i]), // Placeholder
                        ),
                      ),
                    ),
                    if (collaborators.length > 3)
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Text(
                          '+${collaborators.length - 3}',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ),
                ],
              ),
              
              // Note Count Chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.bgDarkPrimary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.description, size: 12, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '$noteCount Not',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
