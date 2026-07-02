import 'package:flutter_test/flutter_test.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_builder_split_config.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';

void main() {
  final alice = GroupMember(
    id: 'm1',
    userId: 'user-a',
    displayName: 'Alice',
    role: 'MEMBER',
  );
  final bob = GroupMember(
    id: 'm2',
    userId: 'user-b',
    displayName: 'Bob',
    role: 'MEMBER',
  );
  final participants = [alice, bob];

  const pizza = ExpenseItem(
    id: 'item-1',
    name: 'Pizza',
    menuItemId: 'menu-1',
    amount: 20,
    quantity: 1,
  );
  const drinks = ExpenseItem(
    id: 'item-2',
    name: 'Drinks',
    menuItemId: 'menu-2',
    amount: 10,
    quantity: 2,
  );

  group('expenseNetTotal', () {
    test('sums subtotal and adjustments', () {
      expect(
        expenseNetTotal(
          itemsSubtotal: 100,
          tax: 10,
          discount: 5,
          tip: 5,
          serviceCharge: 0,
        ),
        110,
      );
    });
  });

  group('isSplitConfigValid', () {
    test('equal split requires participants only', () {
      expect(
        isSplitConfigValid(
          splitType: SplitType.equal,
          participants: participants,
          netTotal: 100,
          customShareAmounts: const {},
          participantPercentages: const {},
          participantWeights: const {},
          items: const [],
          itemAssignments: const {},
        ),
        isTrue,
      );
    });

    test('custom split validates share total', () {
      expect(
        isSplitConfigValid(
          splitType: SplitType.custom,
          participants: participants,
          netTotal: 100,
          customShareAmounts: const {'user-a': 60, 'user-b': 40},
          participantPercentages: const {},
          participantWeights: const {},
          items: const [],
          itemAssignments: const {},
        ),
        isTrue,
      );

      expect(
        isSplitConfigValid(
          splitType: SplitType.custom,
          participants: participants,
          netTotal: 100,
          customShareAmounts: const {'user-a': 60, 'user-b': 30},
          participantPercentages: const {},
          participantWeights: const {},
          items: const [],
          itemAssignments: const {},
        ),
        isFalse,
      );
    });

    test('percentage split validates running total', () {
      expect(
        isSplitConfigValid(
          splitType: SplitType.percentage,
          participants: participants,
          netTotal: 100,
          customShareAmounts: const {},
          participantPercentages: const {'user-a': 60, 'user-b': 40},
          participantWeights: const {},
          items: const [],
          itemAssignments: const {},
        ),
        isTrue,
      );

      expect(
        isSplitConfigValid(
          splitType: SplitType.percentage,
          participants: participants,
          netTotal: 100,
          customShareAmounts: const {},
          participantPercentages: const {'user-a': 50, 'user-b': 40},
          participantWeights: const {},
          items: const [],
          itemAssignments: const {},
        ),
        isFalse,
      );
    });

    test('weighted split requires positive weights', () {
      expect(
        isSplitConfigValid(
          splitType: SplitType.weighted,
          participants: participants,
          netTotal: 100,
          customShareAmounts: const {},
          participantPercentages: const {},
          participantWeights: const {'user-a': 2, 'user-b': 1},
          items: const [],
          itemAssignments: const {},
        ),
        isTrue,
      );

      expect(
        isSplitConfigValid(
          splitType: SplitType.weighted,
          participants: participants,
          netTotal: 100,
          customShareAmounts: const {},
          participantPercentages: const {},
          participantWeights: const {'user-a': 0, 'user-b': 1},
          items: const [],
          itemAssignments: const {},
        ),
        isFalse,
      );
    });

    test('item-wise split requires one assignee per item', () {
      expect(
        isSplitConfigValid(
          splitType: SplitType.itemWise,
          participants: participants,
          netTotal: 40,
          customShareAmounts: const {},
          participantPercentages: const {},
          participantWeights: const {},
          items: const [pizza, drinks],
          itemAssignments: const {
            'Pizza': {'user-a'},
            'Drinks': {'user-b'},
          },
        ),
        isTrue,
      );

      expect(
        isSplitConfigValid(
          splitType: SplitType.itemWise,
          participants: participants,
          netTotal: 40,
          customShareAmounts: const {},
          participantPercentages: const {},
          participantWeights: const {},
          items: const [pizza, drinks],
          itemAssignments: const {
            'Pizza': {'user-a', 'user-b'},
          },
        ),
        isFalse,
      );
    });
  });

  group('buildParticipantPayload', () {
    test('maps custom share amounts', () {
      final payload = buildParticipantPayload(
        splitType: SplitType.custom,
        participants: participants,
        customShareAmounts: const {'user-a': 60, 'user-b': 40},
        participantPercentages: const {},
        participantWeights: const {},
        itemAssignments: const {},
      );

      expect(payload, [
        {'userId': 'user-a', 'shareAmount': 60},
        {'userId': 'user-b', 'shareAmount': 40},
      ]);
    });

    test('maps percentages', () {
      final payload = buildParticipantPayload(
        splitType: SplitType.percentage,
        participants: participants,
        customShareAmounts: const {},
        participantPercentages: const {'user-a': 75, 'user-b': 25},
        participantWeights: const {},
        itemAssignments: const {},
      );

      expect(payload, [
        {'userId': 'user-a', 'percentage': 75},
        {'userId': 'user-b', 'percentage': 25},
      ]);
    });

    test('maps weights', () {
      final payload = buildParticipantPayload(
        splitType: SplitType.weighted,
        participants: participants,
        customShareAmounts: const {},
        participantPercentages: const {},
        participantWeights: const {'user-a': 2, 'user-b': 1},
        itemAssignments: const {},
      );

      expect(payload, [
        {'userId': 'user-a', 'weight': 2},
        {'userId': 'user-b', 'weight': 1},
      ]);
    });

    test('maps item assignments to assignedItemIds', () {
      final payload = buildParticipantPayload(
        splitType: SplitType.itemWise,
        participants: participants,
        customShareAmounts: const {},
        participantPercentages: const {},
        participantWeights: const {},
        itemAssignments: const {
          'Pizza': {'user-a'},
          'Drinks': {'user-b'},
        },
      );

      expect(payload, [
        {'userId': 'user-a', 'assignedItemIds': ['Pizza']},
        {'userId': 'user-b', 'assignedItemIds': ['Drinks']},
      ]);
    });
  });
}
