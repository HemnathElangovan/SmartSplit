import 'package:flutter_test/flutter_test.dart';
import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend_request.dart';
import 'package:smartsplit_app/features/friends/domain/entities/searchable_user.dart';

void main() {
  group('SearchableUser.fromJson', () {
    test('parses numeric phone values safely', () {
      final user = SearchableUser.fromJson({
        'id': 'user-1',
        'username': 'alice',
        'displayName': 'Alice',
        'email': 'alice@example.com',
        'phone': 9876543210,
        'avatarUrl': null,
      });

      expect(user.phone, '9876543210');
      expect(user.id, 'user-1');
    });
  });

  group('FriendRequest.fromJson', () {
    test('parses epoch-second timestamps as DateTime', () {
      final request = FriendRequest.fromJson({
        'id': 'req-1',
        'senderId': 'user-1',
        'receiverId': 'user-2',
        'senderDisplayName': 'Alice',
        'status': 'PENDING',
        'createdAt': 1782878773.781162444,
      });

      expect(request.createdAt, isNotNull);
      expect(request.senderDisplayName, 'Alice');
    });
  });

  group('Friend.fromJson', () {
    test('parses friendsSince epoch timestamps', () {
      final friend = Friend.fromJson({
        'id': 'rel-1',
        'friendUserId': 'user-2',
        'displayName': 'Bob',
        'friendsSince': 1782878773.781162444,
      });

      expect(friend.friendsSince, isNotNull);
      expect(friend.displayName, 'Bob');
    });
  });

  group('PageResponse.fromJson', () {
    test('parses numeric pagination fields safely', () {
      final page = PageResponse.fromJson(
        {
          'content': [
            {
              'id': 'user-1',
              'displayName': 'Alice',
              'email': 'alice@example.com',
            }
          ],
          'page': 0.0,
          'size': 20.0,
          'totalElements': 1.0,
          'totalPages': 1.0,
          'first': true,
          'last': true,
        },
        SearchableUser.fromJson,
      );

      expect(page.page, 0);
      expect(page.size, 20);
      expect(page.totalElements, 1);
      expect(page.content.single.displayName, 'Alice');
    });
  });
}
