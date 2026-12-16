import 'package:campus_market/features/auth/models/auth_user.dart';
import 'package:campus_market/features/auth/repositories/auth_repository.dart';
import 'package:campus_market/features/catalog/models/category.dart';
import 'package:campus_market/features/catalog/repositories/category_repository.dart';
import 'package:campus_market/features/profile/models/profile.dart';
import 'package:campus_market/features/profile/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'catalog_fixture.dart';

class FixtureSession implements AuthSessionReader {
  const FixtureSession();
  @override
  Stream<AuthUser?> watchUser() =>
      Stream.value(const AuthUser(id: 'buyer', email: 'qa@example.invalid'));
}

class FixtureCategories implements CategoryRepository {
  @override
  Future<List<Category>> listActive() async => CatalogFixture().categories;
  @override
  Future<Category?> getById(int id) async =>
      CatalogFixture().categories.where((c) => c.id == id).firstOrNull;
}

class FixtureProfiles extends Fake implements ProfileRepository {
  @override
  Future<PublicSeller?> getSellerForProduct(String id) async =>
      const PublicSeller(
        id: 'seller',
        fullName: 'Vendedor de prueba',
        university: 'Universidad QA',
      );
}
