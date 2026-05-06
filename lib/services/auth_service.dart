import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _keyLoggedIn = 'is_logged_in';
  static const String _keyCurrentUser = 'current_user';

  /// Registrasi akun baru
  static Future<String?> register(
    String username,
    String password,
    String confirmPassword,
  ) async {
    if (username.trim().isEmpty) return 'Username tidak boleh kosong';
    if (password.length < 6) return 'Password minimal 6 karakter';
    if (password != confirmPassword) return 'Konfirmasi password tidak cocok';

    final prefs = await SharedPreferences.getInstance();

    // Cek apakah username sudah terdaftar
    final existingUser = prefs.getString('user_$username');
    if (existingUser != null) return 'Username sudah digunakan';

    // Simpan akun (format: password disimpan dengan key user_{username})
    await prefs.setString('user_$username', password);
    return null; // null = sukses
  }

  /// Login dengan username dan password
  static Future<String?> login(String username, String password) async {
    if (username.trim().isEmpty) return 'Username tidak boleh kosong';
    if (password.isEmpty) return 'Password tidak boleh kosong';

    final prefs = await SharedPreferences.getInstance();
    final storedPassword = prefs.getString('user_$username');

    if (storedPassword == null) return 'Akun tidak ditemukan';
    if (storedPassword != password) return 'Password salah';

    // Simpan sesi login
    await prefs.setBool(_keyLoggedIn, true);
    await prefs.setString(_keyCurrentUser, username);
    return null; // null = sukses
  }

  /// Logout - hapus sesi
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, false);
    await prefs.remove(_keyCurrentUser);
  }

  /// Cek apakah user sudah login
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  /// Ambil username yang sedang login
  static Future<String> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCurrentUser) ?? '';
  }
}
