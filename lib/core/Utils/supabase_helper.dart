import 'dart:io';
import 'package:http/http.dart' as http;

/// Supabase Storage helper.
///
/// The app must be built with --dart-define=SUPABASE_ANON_KEY=<public-anon-key>.
/// Never put a Supabase service_role key in a mobile application.
/// Storage RLS policies must authorize the signed-in user for these operations.
class SupabaseHelper {
  static const String supabaseUrl =
      'https://hmnzovknjzzuyudpyrnu.supabase.co';
  static const String supabaseKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String bucketName = 'images';

  static Map<String, String> get _headers {
    if (supabaseKey.isEmpty) {
      throw StateError(
        'Supabase public key is not configured. Build with '
        '--dart-define=SUPABASE_ANON_KEY=<your-public-anon-key>.',
      );
    }
    return {
      'apikey': supabaseKey,
      'Authorization': 'Bearer $supabaseKey',
    };
  }

  static Future<String> uploadImage(File imageFile) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final path = '$bucketName/$fileName';
    final uri = Uri.parse('$supabaseUrl/storage/v1/object/$path');
    final response = await http.post(
      uri,
      headers: {
        ..._headers,
        'Content-Type': 'image/jpeg',
      },
      body: await imageFile.readAsBytes(),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return '$supabaseUrl/storage/v1/object/public/$path';
    }
    throw Exception('فشل رفع الصورة (HTTP ${response.statusCode})');
  }

  /// Deletes only objects belonging to this project's public images bucket.
  static Future<void> deleteImage(String imageUrl) async {
    try {
      if (imageUrl.isEmpty) return;
      final uri = Uri.tryParse(imageUrl);
      if (uri == null ||
          uri.host != 'hmnzovknjzzuyudpyrnu.supabase.co' ||
          !uri.path.startsWith('/storage/v1/object/public/$bucketName/')) {
        return;
      }
      final objectPath = uri.path.substring(
        '/storage/v1/object/public/'.length,
      );
      final deleteUri = Uri.parse(
        '$supabaseUrl/storage/v1/object/$objectPath',
      );
      final response = await http.delete(
        deleteUri,
        headers: _headers,
      );
      if (response.statusCode != 200 && response.statusCode != 204) {
        // Keep deletion best-effort so it does not interrupt the main UI flow.
        // ignore: avoid_print
        print('Supabase image deletion failed: HTTP ${response.statusCode}');
      }
    } catch (error) {
      // ignore: avoid_print
      print('Supabase image deletion error: $error');
    }
  }
}
