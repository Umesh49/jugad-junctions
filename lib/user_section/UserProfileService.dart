import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart'; // Import this for MediaType
import 'package:image_picker/image_picker.dart';

import '../models/User.dart';

class UserProfileService {
  final String baseUrl;

  UserProfileService({required this.baseUrl});

  Future<bool> verifyPassword(int userId, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/verify-password'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'userId': userId, 'password': password}),
    );

    if (response.statusCode != 200) throw Exception('Invalid password');
    return true;
  }

  Future<User> getUserById(int userId) async {
    final response = await http.get(Uri.parse('$baseUrl/users/$userId'));

    if (response.statusCode == 200) {
      return User.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load user: ${response.body}');
    }
  }

  Future<User> updateUser(int userId, User user, String password) async {
    final response = await http.put(
      Uri.parse('$baseUrl/users/$userId'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({...user.toJson(), 'password': password}),
    );

    if (response.statusCode != 200)
      throw Exception('Failed to update user: ${response.body}');
    return User.fromJson(json.decode(response.body));
  }

  Future<String> uploadProfileImage(XFile image) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/upload-profile-image'),
    );

    // Use MediaType from http_parser
    final imageFile = await http.MultipartFile.fromPath(
      'file',
      image.path,
      contentType: MediaType('image', 'jpeg'),
    );

    request.files.add(imageFile);

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      return responseData['imageUrl'];
    } else {
      throw Exception('Failed to upload image: ${response.body}');
    }
  }
}
