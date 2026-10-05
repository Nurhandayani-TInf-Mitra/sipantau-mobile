import 'package:shared_preferences/shared_preferences.dart';

class SessionService {

  static const String keyToken = 'token';
  static const String keyUsername = 'username';
  static const String keyRole = 'role';
  static const String keyIngatSaya = 'ingat_saya';

  Future<void> simpanSession({
    required String token,
    required String username,
    required String role,
    required bool ingatSaya,
  }) async {

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setString(
      keyToken,
      token,
    );

    await prefs.setString(
      keyUsername,
      username,
    );

    await prefs.setString(
      keyRole,
      role,
    );

    await prefs.setBool(
      keyIngatSaya,
      ingatSaya,
    );
  }

  Future<String?> getToken() async {

    final prefs =
        await SharedPreferences.getInstance();
    
    return prefs.getString(keyToken);
  }

  Future<String?> getUsername() async {

    final prefs =
        await SharedPreferences.getInstance();
    
    return prefs.getString(keyUsername);
  }

  Future<String?> getRole() async {

    final prefs =
        await SharedPreferences.getInstance();
    
    return prefs.getString(keyRole);
  }

  Future<bool> getIngatSaya() async {

    final prefs =
        await SharedPreferences.getInstance();
    
    return prefs.getBool(keyIngatSaya)
        ?? false;
  }

  Future<void> hapusSession() async {

    final prefs =
        await SharedPreferences.getInstance();
    
    await prefs.remove(keyToken);
    await prefs.remove(keyUsername);
    await prefs.remove(keyRole);
    await prefs.remove(keyIngatSaya);
  }
}