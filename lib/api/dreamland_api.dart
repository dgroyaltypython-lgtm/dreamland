import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/property_listing.dart';

class DreamlandApiException implements Exception {
  const DreamlandApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class DreamlandApi {
  DreamlandApi(this.baseUrl);

  final String baseUrl;

  Uri _uri(String path, [Map<String, String>? query]) {
    final root = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    return Uri.parse('$root$path').replace(queryParameters: query?.isEmpty == true ? null : query);
  }

  Future<bool> testConnection() async {
    try {
      final response = await http
          .get(_uri('/api/v1/properties/'), headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw DreamlandApiException('Server returned ${response.statusCode}. Check the website URL and API endpoint.');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map || decoded['results'] is! List) {
        throw const DreamlandApiException('The server responded, but the property API format was not recognised.');
      }
      return true;
    } on DreamlandApiException {
      rethrow;
    } catch (error) {
      throw DreamlandApiException('Connection failed: $error');
    }
  }

  Future<List<PropertyListing>> fetchProperties({String? category, String? district}) async {
    final query = <String, String>{};
    if (category != null && category.isNotEmpty) query['category'] = category;
    if (district != null && district.isNotEmpty) query['district'] = district;
    try {
      final response = await http
          .get(_uri('/api/v1/properties/', query), headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 25));
      if (response.statusCode != 200) {
        throw DreamlandApiException('Property service returned ${response.statusCode}.');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final rows = decoded is Map ? decoded['results'] : null;
      if (rows is! List) throw const DreamlandApiException('Unexpected property list response.');
      return rows
          .whereType<Map>()
          .map((row) => PropertyListing.fromJson(Map<String, dynamic>.from(row)))
          .toList();
    } on DreamlandApiException {
      rethrow;
    } catch (error) {
      throw DreamlandApiException('Unable to load properties: $error');
    }
  }

  Future<PropertyListing> fetchProperty(String slug) async {
    try {
      final response = await http
          .get(_uri('/api/v1/properties/${Uri.encodeComponent(slug)}/'), headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 25));
      if (response.statusCode == 404) throw const DreamlandApiException('This property is no longer available.');
      if (response.statusCode != 200) throw DreamlandApiException('Property service returned ${response.statusCode}.');
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map) throw const DreamlandApiException('Unexpected property detail response.');
      return PropertyListing.fromJson(Map<String, dynamic>.from(decoded));
    } on DreamlandApiException {
      rethrow;
    } catch (error) {
      throw DreamlandApiException('Unable to load property details: $error');
    }
  }
}
