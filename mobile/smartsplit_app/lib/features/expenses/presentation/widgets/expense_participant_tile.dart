import 'package:flutter/material.dart';
import 'package:smartsplit_app/core/users/user_profile.dart';
import 'package:smartsplit_app/core/utils/format_utils.dart';
import 'package:smartsplit_app/core/widgets/app_ui_components.dart';

class ExpenseParticipantTile extends StatelessWidget {
  const ExpenseParticipantTile({
    super.key,
    required this.profile,
    required this.shareAmount,
    required this.currency,
  });

  final ResolvedUserProfile profile;
  final double? shareAmount;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            UserAvatar(
              name: profile.displayName,
              imageUrl: profile.avatarUrl,
              radius: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.displayName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (profile.formattedUsername != null)
                    Text(
                      profile.formattedUsername!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (shareAmount != null)
              Text(
                formatCurrency(shareAmount!, currency),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
