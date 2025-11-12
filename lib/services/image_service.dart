import 'dart:convert';
import 'package:http/http.dart' as http;

class ImageService {
  static const String apiEndpoint = 
      'https://november7-730026606190.europe-west1.run.app/image';

  Future<String> fetchRandomImageUrl() async {
    try {
      final response = await http.get(
        Uri.parse(apiEndpoint),
        headers: {
          'Accept': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['url'] != null && data['url'].toString().isNotEmpty) {
          return data['url'] as String;
        } else {
          throw Exception('Invalid response: missing url');
        }
      } else {
        throw Exception('HTTP error: ${response.statusCode}');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to fetch image: $e');
    }
  }
}

