
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'api_service.dart';

class ProductService {
  // GET PRODUCTS
  static Future<List<dynamic>> getProducts({String? search}) async {
    final query = search != null && search.trim().isNotEmpty
        ? '?search=${Uri.encodeQueryComponent(search.trim())}'
        : '';

    final response = await ApiService.get('/products$query');

    return List<dynamic>.from(response);
  }

  // ADD PRODUCT WITHOUT IMAGE
  static Future<Map<String, dynamic>> addProduct({
    required String name,
    required double price,
    required int stock,
  }) async {
    final response = await ApiService.post(
      '/products',
      body: {
        'name': name,
        'price': price,
        'stock': stock,
      },
    );

    return Map<String, dynamic>.from(response);
  }

  // ADD PRODUCT WITH IMAGE
  static Future<Map<String, dynamic>> addProductWithImage({
    required String name,
    required double price,
    required int stock,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    final uri = Uri.parse('${ApiService.baseUrl}/products/upload');

    final request = http.MultipartRequest('POST', uri);

    request.fields['name'] = name;
    request.fields['price'] = price.toString();
    request.fields['stock'] = stock.toString();

    if (imageBytes != null && imageName != null) {
      final extension = imageName.split('.').last.toLowerCase();

      final MediaType contentType;

      switch (extension) {
        case 'png':
          contentType = MediaType('image', 'png');
          break;
        case 'webp':
          contentType = MediaType('image', 'webp');
          break;
        case 'jpg':
        case 'jpeg':
          contentType = MediaType('image', 'jpeg');
          break;
        default:
          throw Exception('Unsupported image format. Use JPG, PNG, or WEBP.');
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: imageName,
          contentType: contentType,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      return Map<String, dynamic>.from(decoded);
    }

    throw Exception(
      'Failed to upload product. '
      'Status: ${response.statusCode}. '
      'Response: ${response.body}',
    );
  }

  // UPDATE PRODUCT
  static Future<Map<String, dynamic>> updateProduct({
    required int id,
    required String name,
    required double price,
    required int stock,
  }) async {
    final response = await ApiService.put(
      '/products/$id',
      body: {
        'name': name,
        'price': price,
        'stock': stock,
      },
    );

    return Map<String, dynamic>.from(response);
  }

  // DELETE PRODUCT
  static Future<void> deleteProduct(int id) async {
    await ApiService.delete('/products/$id');
  }
}
