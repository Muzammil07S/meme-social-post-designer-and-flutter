import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/design.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  static User? get currentUser => client.auth.currentUser;

  static bool get isLoggedIn => currentUser != null;

  // --- AUTHENTICATION ---
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? username,
  }) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: {'username': username ?? email.split('@').first},
    );

    if (response.user != null) {
      await updateProfile(
        username: username ?? email.split('@').first,
        bio: 'Meme Creator & Designer',
      );
    }
    return response;
  }

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  // --- USER PROFILE ---
  static Future<Map<String, dynamic>?> getProfile() async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final data = await client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data == null) {
        // Create initial profile if missing
        await client.from('profiles').upsert({
          'id': user.id,
          'email': user.email,
          'username': user.userMetadata?['username'] ?? user.email?.split('@').first ?? 'User',
          'bio': 'Meme Creator',
          'updated_at': DateTime.now().toIso8601String(),
        });
        return {
          'id': user.id,
          'email': user.email,
          'username': user.userMetadata?['username'] ?? 'User',
          'bio': 'Meme Creator',
        };
      }
      return data;
    } catch (e) {
      if (kDebugMode) print('Error fetching profile: $e');
      return null;
    }
  }

  static Future<void> updateProfile({
    required String username,
    required String bio,
    String? avatarUrl,
  }) async {
    final user = currentUser;
    if (user == null) return;

    await client.from('profiles').upsert({
      'id': user.id,
      'email': user.email,
      'username': username,
      'bio': bio,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // --- STORAGE BUCKET UPLOAD ---
  static Future<String?> uploadImage(dynamic imageFile, {String bucket = 'meme_bucket'}) async {
    try {
      final user = currentUser;
      final userId = user?.id ?? 'anonymous';
      final fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = 'backgrounds/$fileName';

      if (kIsWeb) {
        if (imageFile is Uint8List) {
          await client.storage.from(bucket).uploadBinary(path, imageFile);
        }
      } else if (imageFile is File) {
        await client.storage.from(bucket).upload(path, imageFile);
      } else if (imageFile is String && imageFile.isNotEmpty) {
        final file = File(imageFile);
        if (await file.exists()) {
          await client.storage.from(bucket).upload(path, file);
        }
      }

      final publicUrl = client.storage.from(bucket).getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      if (kDebugMode) print('Storage Upload Error: $e');
      return null;
    }
  }

  // --- DESIGNS SYNC WITH DB ---
  static Future<void> saveDesignToCloud(Design design) async {
    final user = currentUser;
    if (user == null) return;

    try {
      await client.from('designs').insert({
        'user_id': user.id,
        'title': design.title,
        'text': design.text,
        'bottom_text': design.bottomText,
        'background_color': design.backgroundColorValue,
        'text_color': design.textColorValue,
        'font_size': design.fontSize,
        'image_url': design.imageUrl,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      if (kDebugMode) print('Error saving design to cloud: $e');
    }
  }

  static Future<List<Design>> fetchUserDesigns() async {
    final user = currentUser;
    if (user == null) return [];

    try {
      final response = await client
          .from('designs')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final List data = response as List;
      return data.map((json) {
        return Design(
          id: json['id'] is int ? json['id'] : DateTime.now().millisecondsSinceEpoch,
          title: json['title'] ?? 'Design',
          text: json['text'] ?? '',
          bottomText: json['bottom_text'],
          backgroundColorValue: json['background_color'] ?? 0xFF673AB7,
          textColorValue: json['text_color'] ?? 0xFFFFFFFF,
          fontSize: (json['font_size'] as num?)?.toDouble() ?? 28.0,
          imageUrl: json['image_url'],
        );
      }).toList();
    } catch (e) {
      if (kDebugMode) print('Error fetching cloud designs: $e');
      return [];
    }
  }
}
