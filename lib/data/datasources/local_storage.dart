import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class LocalStorage {
  static const String _keyUsers = 'users';
  static const String _keyCurrentUser = 'currentUser';
  static const String _keyIsLoggedIn = 'isLoggedIn';

  // Save user data for multiple users
  static Future<void> saveUserData(String name, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get existing users
    final usersJson = prefs.getString(_keyUsers) ?? '{}';
    final users = Map<String, dynamic>.from(json.decode(usersJson));
    
    // Add new user
    users[email] = {
      'name': name,
      'email': email,
      'password': password,
    };
    
    // Save updated users
    await prefs.setString(_keyUsers, json.encode(users));
    
    // Set as current user
    await prefs.setString(_keyCurrentUser, email);
  }

  // Get current user data
  static Future<Map<String, String?>> getCurrentUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final currentUserEmail = prefs.getString(_keyCurrentUser);
    
    if (currentUserEmail == null) {
      return {};
    }
    
    final usersJson = prefs.getString(_keyUsers) ?? '{}';
    final users = Map<String, dynamic>.from(json.decode(usersJson));
    
    final userData = users[currentUserEmail] as Map<String, dynamic>?;
    if (userData != null) {
      return {
        'name': userData['name']?.toString(),
        'email': userData['email']?.toString(),
        'password': userData['password']?.toString(),
      };
    }
    
    return {};
  }

  // Get all users (for login validation)
  static Future<Map<String, Map<String, String>>> getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_keyUsers) ?? '{}';
    final users = Map<String, dynamic>.from(json.decode(usersJson));
    
    // Convert to the expected type
    final Map<String, Map<String, String>> result = {};
    users.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        result[key] = {
          'name': value['name']?.toString() ?? '',
          'email': value['email']?.toString() ?? '',
          'password': value['password']?.toString() ?? '',
        };
      }
    });
    
    return result;
  }

  // Set current user
  static Future<void> setCurrentUser(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCurrentUser, email);
  }

  static Future<void> setLoginStatus(bool isLoggedIn) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, isLoggedIn);
  }

  static Future<bool> getLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  static Future<void> clearCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCurrentUser);
    await prefs.setBool(_keyIsLoggedIn, false);
  }

  // For backward compatibility
  static Future<Map<String, String?>> getUserData() async {
    return getCurrentUserData();
  }
}