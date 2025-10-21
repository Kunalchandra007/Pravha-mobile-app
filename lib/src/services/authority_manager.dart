import 'package:shared_preferences/shared_preferences.dart';
import '../models/disaster_alert.dart';

class AuthorityManager {
  static const String _authorityKey = 'current_authority';
  static const String _adminPasswordKey = 'admin_password';
  
  // Default admin password - should be changed in production
  static const String _defaultAdminPassword = 'DisasterMesh2024!Emergency';

  static Future<void> setAuthority(Authority authority) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_authorityKey, authority.name);
  }

  static Future<Authority> getAuthority() async {
    final prefs = await SharedPreferences.getInstance();
    final authorityName = prefs.getString(_authorityKey) ?? Authority.user.name;
    
    try {
      return Authority.values.firstWhere(
        (e) => e.name == authorityName,
        orElse: () => Authority.user,
      );
    } catch (e) {
      return Authority.user;
    }
  }

  static Future<bool> isAdmin() async {
    final authority = await getAuthority();
    return authority == Authority.admin;
  }

  static Future<bool> isUser() async {
    final authority = await getAuthority();
    return authority == Authority.user;
  }

  static Future<bool> verifyAdminPassword(String password) async {
    // In production, this should use secure authentication
    // For now, using a simple password check
    return password == _defaultAdminPassword;
  }

  static Future<void> setAdminPassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_adminPasswordKey, password);
  }

  static Future<String> getAdminPassword() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_adminPasswordKey) ?? _defaultAdminPassword;
  }

  static Future<void> switchToAdmin(String password) async {
    if (await verifyAdminPassword(password)) {
      await setAuthority(Authority.admin);
    } else {
      throw Exception('Invalid admin password');
    }
  }

  static Future<void> switchToUser() async {
    await setAuthority(Authority.user);
  }

  static Future<String> getAuthorityDisplayName() async {
    final authority = await getAuthority();
    switch (authority) {
      case Authority.admin:
        return 'Admin';
      case Authority.user:
        return 'User';
      case Authority.all:
        return 'All';
    }
  }

  static Future<String> getAuthorityDescription() async {
    final authority = await getAuthority();
    switch (authority) {
      case Authority.admin:
        return 'Emergency Response Authority - Can broadcast alerts and manage emergency situations';
      case Authority.user:
        return 'Regular User - Can send SOS signals and receive emergency alerts';
      case Authority.all:
        return 'All Users - Can send and receive all types of alerts';
    }
  }
}
