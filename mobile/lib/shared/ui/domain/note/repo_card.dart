import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class RepoCard extends StatelessWidget {
  final String title;
  final bool isPrivate;
  final bool isShared;
  final bool isArchived;
  final int noteCount;
  final List<String> collaborators;
  final Color? folderColor;
  final String? repositoryId;
  final VoidCallback? onManage;

  const RepoCard({
    super.key,
    required this.title,
    this.isPrivate = true,
    this.isShared = false,
    this.isArchived = false,
    required this.noteCount,
    this.collaborators = const [],
    this.folderColor,
    this.repositoryId,
    this.onManage,
  });

  @override
  Widget build(BuildContext context) {
    Color iconColor = folderColor ?? AppColors.lightPrimary;
    if (isShared) iconColor = AppColors.successPrimary;
    if (isArchived) iconColor = AppColors.lightBody;

    String subtitle = 'Gizli Depo';
    IconData statusIcon = Icons.lock;

    if (isShared) {
      subtitle = 'Paylaşılan Depo';
      statusIcon = Icons.public;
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
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.darkBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.folder, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),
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
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: AppColors.lightBody),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'manage', child: Text('Depoya Git')),
                ],
                onSelected: (value) {
                  if (value == 'manage') onManage?.call();
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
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
                          backgroundImage: NetworkImage(collaborators[i]),
                        ),
                      ),
                    ),
                  if (collaborators.length > 3)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(
                        '+${collaborators.length - 3}',
                        style: const TextStyle(
                            color: AppColors.lightBody, fontSize: 12),
                      ),
                    ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.darkBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.description,
                        size: 12, color: AppColors.lightBody),
                    const SizedBox(width: 4),
                    Text(
                      '$noteCount Not',
                      style: const TextStyle(
                          color: AppColors.lightBody, fontSize: 11),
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
