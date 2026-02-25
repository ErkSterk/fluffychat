import 'dart:convert';
import 'package:http/http.dart' as http;

class GiphyService {
  static const _baseUrl = 'https://api.giphy.com/v1/gifs';
  static const String apiKey=String.fromEnvironment('GIPHY_API_KEY');

  GiphyService();

  Future<List<String>> search(String query) async {
    final url = Uri.parse(
      '$_baseUrl/search'
          '?api_key=$apiKey'
          '&q=$query'
          '&limit=30'
          '&rating=r',
    );

    final res = await http.get(url);
    final data = jsonDecode(res.body);

    return (data['data'] as List)
        .map((gif) => gif['images']['fixed_width']['url'] as String)
        .toList();
  }

  Future<List<String>> trending() async {
    final url = Uri.parse(
      '$_baseUrl/trending'
          '?api_key=$apiKey'
          '&limit=30'
          '&rating=r',
    );

    final res = await http.get(url);
    final data = jsonDecode(res.body);

    return (data['data'] as List)
        .map((gif) => gif['images']['fixed_width']['url'] as String)
        .toList();
  }
}