import 'package:mockito/mockito.dart';
import 'package:nonna_app/core/constants/supabase_tables.dart';

import 'fake_postgrest_builders.dart';
import '../mocks/mock_services.mocks.dart';

/// Stubs membership + profile batch fetch used by [NewFollowersNotifier].
void stubNewFollowersDatabaseFetch(
  MockDatabaseService database, {
  required List<Map<String, dynamic>> memberships,
  List<Map<String, dynamic>>? profiles,
}) {
  when(
    database.select(SupabaseTables.babyMemberships),
  ).thenAnswer((_) => FakePostgrestBuilder(memberships));

  final profileRows = profiles ??
      memberships
          .map((m) => m['user_id'] as String)
          .toSet()
          .map(
            (userId) => {
              SupabaseTables.userId: userId,
              SupabaseTables.displayName: 'User $userId',
              SupabaseTables.avatarUrl: null,
            },
          )
          .toList();

  when(
    database.select(SupabaseTables.userProfiles, columns: anyNamed('columns')),
  ).thenAnswer((_) => FakePostgrestBuilder(profileRows));
}

/// Avoid network calls when resolving gallery photo URLs in provider tests.
void stubGalleryStorageUrls(MockStorageService storage) {
  when(storage.getSignedUrl(any, any)).thenAnswer(
    (invocation) async => invocation.positionalArguments[1] as String,
  );
  when(storage.getPublicUrl(any, any)).thenAnswer(
    (invocation) => 'https://example.com/${invocation.positionalArguments[1]}',
  );
}
