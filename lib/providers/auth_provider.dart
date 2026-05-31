// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_models.dart';

class AuthProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  AppUser? _currentUser;
  bool _loading = false;

  AppUser? get currentUser => _currentUser;
  bool get loading => _loading;
  bool get isLoggedIn => _currentUser != null;
  bool get isOwner => _currentUser?.isOwner ?? false;

  Future<void> loadCurrentUser() async {
    final session = _supabase.auth.currentSession;
    if (session == null) return;
    await _fetchUserProfile(session.user.id);
  }

  Future<void> _fetchUserProfile(String uid) async {
    try {
      final data = await _supabase.from('users').select().eq('id', uid).single();
      _currentUser = AppUser.fromMap(data);
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching user: $e');
    }
  }

  Future<String?> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    String role = 'customer',
  }) async {
    _loading = true;
    notifyListeners();
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );
      if (response.user == null) return 'Registration failed';

      final profile = AppUser(
        id: response.user!.id,
        email: email,
        name: name,
        phone: phone,
        role: role,
        createdAt: DateTime.now(),
      );

      await _supabase.from('users').insert(profile.toMap());
      _currentUser = profile;
      return null; // null = success
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    _loading = true;
    notifyListeners();
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user == null) return 'Login failed';
      await _fetchUserProfile(response.user!.id);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<String?> updateProfile({
    String? name,
    String? phone,
    String? address,
  }) async {
    if (_currentUser == null) return 'Not logged in';
    try {
      final updates = <String, dynamic>{
        if (name != null) 'name': name,
        if (phone != null) 'phone': phone,
        if (address != null) 'address': address,
      };
      await _supabase.from('users').update(updates).eq('id', _currentUser!.id);
      await _fetchUserProfile(_currentUser!.id);
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}
