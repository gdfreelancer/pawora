import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum AppRole { owner, doctor }

class RoleManager {
  static const _storage = FlutterSecureStorage();
  static const _roleKey = 'pawora_selected_role';

  static Future<AppRole?> readRole() async {
    final value = await _storage.read(key: _roleKey);
    return switch (value) {
      'owner' => AppRole.owner,
      'doctor' => AppRole.doctor,
      _ => null,
    };
  }

  // The first selected role is permanent for this installation.
  static Future<void> saveRole(AppRole role) async {
    if (await readRole() != null) return;
    await _storage.write(
      key: _roleKey,
      value: role == AppRole.owner ? 'owner' : 'doctor',
    );
  }
}
