import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';

const double _amountTolerance = 0.01;

String expenseItemAssignmentKey(ExpenseItem item) => item.name;

double expenseNetTotal({
  required double itemsSubtotal,
  required double tax,
  required double discount,
  required double tip,
  required double serviceCharge,
}) =>
    itemsSubtotal + tax + tip + serviceCharge - discount;

List<GroupMember> resolveEffectiveParticipants(
  List<GroupMember> selected,
  List<GroupMember> allMembers,
) {
  if (selected.isNotEmpty) return selected;
  return allMembers;
}

bool amountsEqual(double a, double b, {double tolerance = _amountTolerance}) =>
    (a - b).abs() <= tolerance;

bool isSplitConfigValid({
  required SplitType splitType,
  required List<GroupMember> participants,
  required double netTotal,
  required Map<String, double> customShareAmounts,
  required Map<String, double> participantPercentages,
  required Map<String, int> participantWeights,
  required List<ExpenseItem> items,
  required Map<String, Set<String>> itemAssignments,
}) {
  if (participants.isEmpty) return false;

  switch (splitType) {
    case SplitType.equal:
      return true;
    case SplitType.custom:
      if (participants.any((p) => !customShareAmounts.containsKey(p.userId))) {
        return false;
      }
      final total = participants.fold<double>(
        0,
        (sum, p) => sum + (customShareAmounts[p.userId] ?? 0),
      );
      return amountsEqual(total, netTotal);
    case SplitType.percentage:
      if (participants.any(
        (p) => !participantPercentages.containsKey(p.userId),
      )) {
        return false;
      }
      final total = participants.fold<double>(
        0,
        (sum, p) => sum + (participantPercentages[p.userId] ?? 0),
      );
      return amountsEqual(total, 100);
    case SplitType.weighted:
      return participants.every((p) {
        final weight = participantWeights[p.userId];
        return weight != null && weight > 0;
      });
    case SplitType.itemWise:
      if (items.isEmpty) return false;
      for (final item in items) {
        final key = expenseItemAssignmentKey(item);
        final assignees = itemAssignments[key];
        if (assignees == null || assignees.length != 1) return false;
      }
      return true;
  }
}

double customShareTotal(
  List<GroupMember> participants,
  Map<String, double> customShareAmounts,
) =>
    participants.fold<double>(
      0,
      (sum, p) => sum + (customShareAmounts[p.userId] ?? 0),
    );

double percentageTotal(
  List<GroupMember> participants,
  Map<String, double> participantPercentages,
) =>
    participants.fold<double>(
      0,
      (sum, p) => sum + (participantPercentages[p.userId] ?? 0),
    );

List<Map<String, dynamic>> buildParticipantPayload({
  required SplitType splitType,
  required List<GroupMember> participants,
  required Map<String, double> customShareAmounts,
  required Map<String, double> participantPercentages,
  required Map<String, int> participantWeights,
  required Map<String, Set<String>> itemAssignments,
}) {
  return participants.map((member) {
    final payload = <String, dynamic>{'userId': member.userId};
    switch (splitType) {
      case SplitType.equal:
        break;
      case SplitType.custom:
        payload['shareAmount'] = customShareAmounts[member.userId];
        break;
      case SplitType.percentage:
        payload['percentage'] = participantPercentages[member.userId];
        break;
      case SplitType.weighted:
        payload['weight'] = participantWeights[member.userId];
        break;
      case SplitType.itemWise:
        final assignedIds = <String>[];
        itemAssignments.forEach((itemKey, userIds) {
          if (userIds.contains(member.userId)) {
            assignedIds.add(itemKey);
          }
        });
        payload['assignedItemIds'] = assignedIds;
        break;
    }
    return payload;
  }).toList();
}
