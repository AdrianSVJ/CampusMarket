import '../models/profile.dart';

abstract interface class ProfileRepository {
  Future<Profile?> getCurrentProfile();

  Future<Profile> saveCurrentProfile({
    required String fullName,
    required String university,
    Uri? avatarUrl,
  });
}
