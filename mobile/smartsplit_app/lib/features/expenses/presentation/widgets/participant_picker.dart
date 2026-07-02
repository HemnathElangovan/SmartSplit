import 'package:flutter/material.dart';
import 'package:smartsplit_app/core/widgets/app_ui_components.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';

class ParticipantPicker extends StatelessWidget {
  const ParticipantPicker({
    super.key,
    required this.members,
    required this.selected,
    required this.onToggle,
    this.onSelectAll,
    this.currentUserId,
    this.emptyMeansAll = false,
  });

  final List<GroupMember> members;
  final List<GroupMember> selected;
  final ValueChanged<GroupMember> onToggle;
  final VoidCallback? onSelectAll;
  final String? currentUserId;
  final bool emptyMeansAll;

  bool _isSelected(GroupMember member) =>
      selected.any((m) => m.userId == member.userId);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allSelected = selected.length == members.length && members.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Who is this expense for?',
                style: theme.textTheme.titleSmall,
              ),
            ),
            if (onSelectAll != null)
              TextButton(
                onPressed: onSelectAll,
                child: Text(allSelected ? 'Clear Selection' : 'Select All Members'),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          emptyMeansAll
              ? 'Leave everyone unchecked to include all ${members.length} group members.'
              : '${selected.length} of ${members.length} selected',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ...members.map((member) {
          final isMe = member.userId == currentUserId;
          final isSelected = _isSelected(member);
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
                width: isSelected ? 2 : 1,
              ),
              color: isSelected
                  ? theme.colorScheme.primaryContainer.withValues(alpha: 0.2)
                  : null,
            ),
            child: CheckboxListTile(
              value: isSelected,
              onChanged: (_) => onToggle(member),
              secondary: UserAvatar(
                name: member.displayName,
                imageUrl: member.avatarUrl,
                radius: 20,
              ),
              title: Text(
                isMe ? '${member.displayName} (You)' : member.displayName,
              ),
              subtitle: Text(
                member.role,
                style: theme.textTheme.bodySmall,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }),
      ],
    );
  }
}
