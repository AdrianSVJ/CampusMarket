import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_access.dart';
import '../models/profile.dart';
import 'profile_repository.dart';

final class SupabaseProfileRepository implements ProfileRepository {
  const SupabaseProfileRepository(this.client);
  final SupabaseClient client;

  static Profile _profile(Map<String, dynamic> row) => Profile(
    id: row['id'],
    fullName: row['full_name'],
    university: row['university'],
    avatarUrl: row['avatar_url'] == null ? null : Uri.parse(row['avatar_url']),
    createdAt: DateTime.parse(row['created_at']).toUtc(),
    updatedAt: DateTime.parse(row['updated_at']).toUtc(),
  );

  @override
  Future<Profile?> getCurrentProfile() => withSession(client, (id) async {
    final profiles = client.from('profiles');
    var row = await profiles.select().eq('id', id).maybeSingle();
    if (row == null) {
      final metadata = client.auth.currentUser?.userMetadata;
      final name = metadata?['full_name'];
      final university = metadata?['university'];
      if (name is String &&
          university is String &&
          name.trim().length >= 2 &&
          name.trim().length <= 100 &&
          university.trim().length >= 2 &&
          university.trim().length <= 120) {
        // A concurrent first visit must not replace a profile already edited.
        await profiles.upsert(
          {'id': id, 'full_name': name.trim(), 'university': university.trim()},
          onConflict: 'id',
          ignoreDuplicates: true,
        );
        row = await profiles.select().eq('id', id).maybeSingle();
      }
    }
    return row == null ? null : _profile(row);
  });

  @override
  Future<Profile> saveCurrentProfile({
    required String fullName,
    required String university,
    Uri? avatarUrl,
  }) => withSession(
    client,
    (_) async => _profile(
      await client
          .rpc(
            'save_my_profile',
            params: {
              'display_name': fullName,
              'school': university,
              'avatar': avatarUrl?.toString(),
            },
          )
          .select()
          .single(),
    ),
  );

  @override
  Future<PublicSeller?> getSellerForProduct(String productId) =>
      withSession(client, (_) async {
        final row = await client
            .rpc('get_product_seller', params: {'product_id': productId})
            .select()
            .maybeSingle();
        return row == null
            ? null
            : PublicSeller(
                id: row['id'],
                fullName: row['full_name'],
                university: row['university'],
                avatarUrl: row['avatar_url'] == null
                    ? null
                    : Uri.parse(row['avatar_url']),
              );
      });
}
