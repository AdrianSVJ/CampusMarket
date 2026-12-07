import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_access.dart';
import '../models/category.dart';
import 'category_repository.dart';

final class SupabaseCategoryRepository implements CategoryRepository {
  const SupabaseCategoryRepository(this.client);
  final SupabaseClient client;

  static Category _category(Map<String, dynamic> row) =>
      Category(id: row['id'], name: row['name'], isActive: row['is_active']);

  @override
  Future<List<Category>> listActive() => withSession(client, (_) async {
    final rows = await client
        .from('categories')
        .select()
        .eq('is_active', true)
        .order('name', ascending: true)
        .order('id', ascending: true);
    return rows.map(_category).toList(growable: false);
  });

  @override
  Future<Category?> getById(int categoryId) => withSession(client, (_) async {
    final row = await client
        .from('categories')
        .select()
        .eq('id', categoryId)
        .maybeSingle();
    return row == null ? null : _category(row);
  });
}
