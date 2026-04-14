import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/models/user_search_result.dart';
import 'package:mobile/features/discovery/data/user_search_repository.dart';

class UserSearchInviteField extends StatefulWidget {
  final ValueChanged<String> onUserNameChanged;
  final bool isDark;

  const UserSearchInviteField({
    super.key,
    required this.onUserNameChanged,
    required this.isDark,
  });

  @override
  State<UserSearchInviteField> createState() => _UserSearchInviteFieldState();
}

class _UserSearchInviteFieldState extends State<UserSearchInviteField> {
  final _ctrl = TextEditingController();
  final _focusNode = FocusNode();
  final _searchRepo = UserSearchRepository();

  List<UserSearchResult> _results = [];
  Timer? _debounce;
  bool _isSearching = false;

  @override
  void dispose() {
    _ctrl.dispose();
    _focusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    widget.onUserNameChanged(value);
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      if (value.trim().length < 2) {
        setState(() {
          _results = [];
          _isSearching = false;
        });
        return;
      }
      setState(() => _isSearching = true);
      try {
        final results = await _searchRepo.searchUsers(value.trim(), pageSize: 5);
        if (mounted) setState(() {
          _results = results;
          _isSearching = false;
        });
      } catch (_) {
        if (mounted) setState(() {
          _results = [];
          _isSearching = false;
        });
      }
    });
  }

  void _selectUser(UserSearchResult user) {
    _ctrl.text = user.userName;
    widget.onUserNameChanged(user.userName);
    setState(() => _results = []);
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _ctrl,
          focusNode: _focusNode,
          onChanged: _onChanged,
          style: GoogleFonts.lexend(
            color: isDark ? AppColors.white : AppColors.black,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            labelText: 'Kullanıcı Adı',
            hintText: 'Aramak için yazın...',
            suffixIcon: _isSearching
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
          ),
        ),
        if (_results.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 4),
            constraints: const BoxConstraints(maxHeight: 180),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E2E) : AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark
                    ? AppColors.white.withOpacity(0.1)
                    : AppColors.black.withOpacity(0.08),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: _results.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color: isDark
                    ? AppColors.white.withOpacity(0.05)
                    : AppColors.black.withOpacity(0.05),
              ),
              itemBuilder: (context, i) {
                final user = _results[i];
                return InkWell(
                  onTap: () => _selectUser(user),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor:
                              const Color(0xFF6366F1).withOpacity(0.15),
                          backgroundImage: user.avatarUrl != null
                              ? NetworkImage(user.avatarUrl!)
                              : null,
                          child: user.avatarUrl == null
                              ? Text(
                                  user.fullName.isNotEmpty
                                      ? user.fullName[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    color: Color(0xFF6366F1),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                style: GoogleFonts.lexend(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.white
                                      : AppColors.black,
                                ),
                              ),
                              Text(
                                '@${user.userName}',
                                style: GoogleFonts.lexend(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppColors.white38
                                      : AppColors.black38,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.add, size: 16,
                            color: Color(0xFF6366F1)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
