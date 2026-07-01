import 'package:flutter/material.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';

class ParticipantPicker extends StatelessWidget {
  const ParticipantPicker({
    super.key,
    required this.members,
    required this.selected,
    required this.onToggle,
    this.onSelectAll,
    this.currentUserId,
  });

  final List<GroupMember> members;
  final List<GroupMember> selected;
  final ValueChanged<GroupMember> onToggle;
  final VoidCallback? onSelectAll;
  final String? currentUserId;

  bool _isSelected(GroupMember member) =>
      selected.any((m) => m.userId == member.userId);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              'Select Participants',
              style: theme.textTheme.titleMedium,
            ),
            const Spacer(),
            if (onSelectAll != null)
              TextButton(
                onPressed: onSelectAll,
                child: Text(
                  selected.length == members.length
                      ? 'Deselect All'
                      : 'Select All',
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${selected.length} of ${members.length} selected',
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
              secondary: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  member.displayName.characters.first.toUpperCase(),
                  style: theme.textTheme.labelMedium,
                ),
              ),
              title: Text(member.displayName),
              subtitle: Text(
                [
                  if (isMe) 'You',
                  member.role,
                  member.email,
                ].whereType<String>().join(' · '),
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
