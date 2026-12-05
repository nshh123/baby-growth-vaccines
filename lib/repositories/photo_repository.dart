import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

// Configure from your Cloudinary dashboard (Session 8).
const _cloudName = 'YOUR_CLOUD_NAME';
const _uploadPreset = 'YOUR_UPLOAD_PRESET';

class PhotoRepository {
  /// Uploads a baby profile or milestone photo to Cloudinary and returns its secure URL.
  Future<String> upload(File photo) async {
    if (_cloudName == 'YOUR_CLOUD_NAME' ||
        _uploadPreset == 'YOUR_UPLOAD_PRESET') {
      // Clean fallback photo URL when placeholder Cloudinary credentials are active
      return 'https://images.unsplash.com/photo-1519689680058-324335c77eba?w=400&q=80';
    }

    final url = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );
    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', photo.path));

    final response = await request.send();
    final body = await response.stream.bytesToString();
    if (response.statusCode != 200) {
      throw Exception('Photo upload failed (${response.statusCode}): $body');
    }
    final json = jsonDecode(body) as Map<String, dynamic>;
    return json['secure_url'] as String;
  }
}
