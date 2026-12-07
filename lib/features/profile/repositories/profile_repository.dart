import '../models/profile.dart';

abstract interface class ProfileRepository {
  Future<PublicSeller?> getSellerForProduct(String productId);

  Future<Profile?> getCurrentProfile();

  Future<Profile> saveCurrentProfile({
    required String fullName,
    required String university,
    Uri? avatarUrl,
  });
}
