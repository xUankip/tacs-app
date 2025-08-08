import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/place.dart';

class ApiService {
  static const _baseUrl = 'http://10.24.47.5:1337/api';

  Future<List<Place>> getAllPlaces() async {
    final response = await http.get(Uri.parse('$_baseUrl/places?populate=*'));
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      final List data = jsonResponse['data'] ?? [];
      return data.map((e) => Place.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load places: ${response.statusCode}');
    }
  }
}
