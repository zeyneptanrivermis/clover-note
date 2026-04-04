import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../../features/repository/presentation/pages/repository_management_page.dart';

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
    Color iconColor = folderColor ?? AppColors.lightPrimary;
    if (isShared) iconColor = AppColors.successPrimary; // Greenish
    if (isArchived) iconColor = AppColors.lightBody;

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
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder.withOpacity(0.5)),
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
                  color: AppColors.darkBackground,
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
                        color: AppColors.lightHeading,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(statusIcon, size: 12, color: AppColors.lightBody),
                        const SizedBox(width: 4),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: AppColors.lightBody,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // More Menu
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: AppColors.lightBody),
                itemBuilder: (context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem(
                    value: 'manage',
                    child: Text('Depoyu Yönet'),
                  ),
                  const PopupMenuItem(value: 'share', child: Text('Paylaş')),
                ],
                onSelected: (value) {
                  if (value == 'manage') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            RepositoryManagementPage(repoName: title),
                      ),
                    );
                  }
                },
              ),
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
                        backgroundColor: AppColors.darkSurface,
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: AppColors.lightPrimary,
                          backgroundImage: NetworkImage(
                            collaborators[i],
                          ), // Placeholder
                        ),
                      ),
                    ),
                  if (collaborators.length > 3)
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: Text(
                        '+${collaborators.length - 3}',
                        style: const TextStyle(
                          color: AppColors.lightBody,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),

              // Note Count Chip
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.darkBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.description,
                      size: 12,
                      color: AppColors.lightBody,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$noteCount Not',
                      style: const TextStyle(
                        color: AppColors.lightBody,
                        fontSize: 11,
                      ),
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










