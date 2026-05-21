import 'dart:convert';
import 'dart:io';

import 'package:evos/config/cloudinary_config.dart';
import 'package:http/http.dart' as http;

class CloudinaryService {
  Future<String> uploadImage(File imageFile) async {
    final url = Uri.parse(
      'https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/image/upload',
    );

    print('CLOUDINARY URL: $url');
    print('CLOUDINARY PRESET: ${CloudinaryConfig.uploadPreset}');
    print('IMAGE PATH: ${imageFile.path}');

    final request = http.MultipartRequest('POST', url);

    request.fields['upload_preset'] = CloudinaryConfig.uploadPreset;

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    print('CLOUDINARY STATUS: ${response.statusCode}');
    print('CLOUDINARY BODY: ${response.body}');

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(response.body);
    }

    final data = jsonDecode(response.body);

    return data['secure_url'];
  }
}