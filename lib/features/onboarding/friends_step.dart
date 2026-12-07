import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/leetcode_profile.dart';
import '../../services/leetcode/leetcode_exceptions.dart';
import '../../shared/widgets/common/clash_button.dart';
import '../../shared/widgets/common/difficulty_bar.dart';
import '../../shared/widgets/common/editorial_badge.dart';

class FriendsStep extends StatefulWidget {
  const FriendsStep({
    super.key,
    required this.currentUser,
    required this.initialFriends,
    required this.onValidateUsername,
    required this.onFriendsChanged,
    required this.onNext,
    required this.onBack,
    this.hapticsEnabled = true,
    this.reduceMotion = false,
  });

  final LeetCodeProfile currentUser;
  final List<LeetCodeProfile> initialFriends;
  final Future<LeetCodeProfile> Function(String username) onValidateUsername;
  final ValueChanged<List<LeetCodeProfile>> onFriendsChanged;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final bool hapticsEnabled;
  final bool reduceMotion;

  @override
  State<FriendsStep> createState() => _FriendsStepState();
}

class _FriendsStepState extends State<FriendsStep> {
  final TextEditingController _controller = TextEditingController();
  late List<LeetCodeProfile> _friends;
  bool _isValidating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _friends = List<LeetCodeProfile>.from(widget.initialFriends);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addFriend() async {
    final raw = _controller.text.trim();
    if (raw.isEmpty) {
      setState(() => _errorMessage = 'Enter a friend\'s LeetCode username.');
      return;
    }

    if (raw.toLowerCase() == widget.currentUser.username.toLowerCase()) {
      setState(
        () => _errorMessage = 'You cannot add your own username as a friend.',
      );
      return;
    }

    final duplicateLocal = _friends.any(
      (f) => f.username.toLowerCase() == raw.toLowerCase(),
    );
    if (duplicateLocal) {
      setState(() => _errorMessage = '@$raw has already been added.');
      return;
    }

    setState(() {
      _isValidating = true;
      _errorMessage = null;
    });

    try {
      final profile = await widget.onValidateUsername(raw);
      if (!mounted) return;

      if (profile.username.toLowerCase() ==
          widget.currentUser.username.toLowerCase()) {
        setState(() {
          _isValidating = false;
          _errorMessage = 'You cannot add your own username as a friend.';
        });
        return;
      }

      final duplicateCanonical = _friends.any(
        (f) => f.username.toLowerCase() == profile.username.toLowerCase(),
      );
      if (duplicateCanonical) {
        setState(() {
          _isValidating = false;
          _errorMessage = '@${profile.username} has already been added.';
        });
        return;
      }

      MotionUtils.heavyClash(enabled: widget.hapticsEnabled);
      _controller.clear();
      FocusScope.of(context).unfocus();
      setState(() {
        _friends = [..._friends, profile];
        _isValidating = false;
      });
      widget.onFriendsChanged(_friends);
    } on LeetCodeException catch (e) {
      if (!mounted) return;
      setState(() {
        _isValidating = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isValidating = false;
        _errorMessage = 'Unable to verify @$raw right now.';
      });
    }
  }

  void _removeFriend(String username) {
    MotionUtils.mediumImpact(enabled: widget.hapticsEnabled);
    setState(() {
      _friends = _friends
          .where((f) => f.username.toLowerCase() != username.toLowerCase())
          .toList();
    });
    widget.onFriendsChanged(_friends);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EditorialBadge(
          text: 'STEP 03 // RECRUIT RIVALS',
          leadingDotColor: AppColors.accentBlue,
        ),
        const SizedBox(height: 12),
        Text(
          'ADD YOUR\nFRIENDS',
          style: AppTypography.displayHero(
            fontSize: 40,
            color: AppColors.offWhite,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Add friends by LeetCode handle, or continue solo and add rivals later.',
          style: AppTypography.body(
            fontSize: 13.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: _errorMessage != null
                  ? AppColors.vermilionRed
                  : AppColors.borderStrong,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      enabled: !_isValidating,
                      style: AppTypography.body(
                        fontSize: 14,
                        color: AppColors.offWhite,
                      ),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addFriend(),
                      onChanged: (_) {
                        if (_errorMessage != null) {
                          setState(() => _errorMessage = null);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Friend LeetCode username',
                        hintStyle: AppTypography.body(
                          fontSize: 13.5,
                          color: AppColors.textMuted,
                        ),
                        prefixText: '@ ',
                        prefixStyle: AppTypography.statLabel(
                          fontSize: 13,
                          color: AppColors.accentBlue,
                        ),
                        filled: true,
                        fillColor: AppColors.obsidianBlack,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        enabledBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(3)),
                          borderSide: BorderSide(color: AppColors.borderSubtle),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(3)),
                          borderSide: BorderSide(
                            color: AppColors.accentBlue,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ClashButton(
                    label: _isValidating ? 'CHECKING' : 'ADD',
                    icon: Icons.person_add_sharp,
                    isLoading: _isValidating,
                    backgroundColor: AppColors.accentBlue,
                    borderColor: AppColors.accentBlue,
                    onPressed: _addFriend,
                    hapticsEnabled: widget.hapticsEnabled,
                    reduceMotion: widget.reduceMotion,
                    compact: true,
                  ),
                ],
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  style: AppTypography.bodySmall(
                    fontSize: 12,
                    color: AppColors.vermilionRed,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_friends.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Text(
              '0 friends added yet. You can proceed with zero friends and add rivals anytime.',
              style: AppTypography.bodySmall(fontSize: 12.5),
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < _friends.length; i++) ...[
                _FriendPreviewTile(
                  profile: _friends[i],
                  onRemove: () => _removeFriend(_friends[i].username),
                  reduceMotion: widget.reduceMotion,
                ),
                if (i < _friends.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
        const SizedBox(height: 22),
        Row(
          children: [
            ClashButton(
              label: 'BACK',
              icon: Icons.arrow_back_sharp,
              backgroundColor: AppColors.surfaceCard,
              borderColor: AppColors.borderStrong,
              onPressed: _isValidating ? null : widget.onBack,
              hapticsEnabled: widget.hapticsEnabled,
              reduceMotion: widget.reduceMotion,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ClashButton(
                label: _friends.isEmpty
                    ? 'CONTINUE (0 FRIENDS)'
                    : 'CONTINUE (${_friends.length} ADDED)',
                icon: Icons.arrow_forward_sharp,
                onPressed: _isValidating ? null : widget.onNext,
                hapticsEnabled: widget.hapticsEnabled,
                reduceMotion: widget.reduceMotion,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FriendPreviewTile extends StatelessWidget {
  const _FriendPreviewTile({
    required this.profile,
    required this.onRemove,
    required this.reduceMotion,
  });

  final LeetCodeProfile profile;
  final VoidCallback onRemove;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      key: ValueKey('onb_friend_${profile.username}'),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '@${profile.username}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.editorialTitle(
                    fontSize: 15.5,
                    color: AppColors.offWhite,
                  ),
                ),
              ),
              EditorialBadge(
                text: '${profile.totalSolved} SOLVED',
                backgroundColor: AppColors.surfaceHighlight,
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: onRemove,
                tooltip: 'Remove @${profile.username}',
                icon: const Icon(
                  Icons.close_sharp,
                  size: 18,
                  color: AppColors.vermilionRed,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 8),
          DifficultyBreakdownBar(
            easy: profile.easySolved,
            medium: profile.mediumSolved,
            hard: profile.hardSolved,
          ),
        ],
      ),
    );

    if (reduceMotion) return card;
    return card
        .animate()
        .fadeIn(duration: 240.ms)
        .slideX(begin: 0.05, end: 0, duration: 240.ms);
  }
}
