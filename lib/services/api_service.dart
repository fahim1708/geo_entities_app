import 'dart:io';
import 'package:dio/dio.dart';
import '../models/entity.dart'; // Ensure this path is correct based on your project structure

class ApiService {
  // Base URL for the API endpoint. All requests will go to this PHP file.
  static const String apiUrl = 'https://labs.anontech.info/cse489/t3/api.php';
  // Base URL for constructing full image URLs.
  static const String imageBaseUrl = 'https://labs.anontech.info/cse489/t3/';

  // Dio instance for making HTTP requests.
  // BaseOptions are configured here for cleaner request calls.
  final Dio _dio = Dio(BaseOptions(
    baseUrl: apiUrl, // Set the base URL for all requests made by this Dio instance
    // You can also add other common options here, like connection timeouts
    // connectTimeout: Duration(seconds: 5),
    // receiveTimeout: Duration(seconds: 3),
  ));

  /// Fetches all geographic entities from the API.
  /// Returns a [List<Entity>] on success.
  /// Throws an [Exception] if the API call fails.
  Future<List<Entity>> fetchEntities() async {
    try {
      // Perform a GET request to the base API URL.
      final response = await _dio.get(''); // '' because baseUrl is already set
      if (response.statusCode == 200) {
        // Parse the list of data received from the API.
        List data = response.data;
        // Map the raw JSON data to a list of Entity objects.
        return data.map((e) => Entity.fromJson(e)).toList();
      } else {
        // Throw an exception for non-200 status codes.
        throw Exception('Failed to fetch entities: Status Code ${response.statusCode}');
      }
    } on DioException catch (e) {
      // Catch Dio-specific errors (e.g., network issues, bad responses).
      print('Dio error fetching entities: ${e.message}');
      throw Exception('Network or API error: ${e.message}');
    } catch (e) {
      // Catch any other unexpected errors.
      print('Unexpected error fetching entities: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }

  /// Creates a new geographic entity.
  /// Requires title, latitude, longitude, and an image file.
  /// Returns the ID of the created entity on success.
  /// Throws an [Exception] if the creation fails.
  Future<int> createEntity({
    required String title,
    required double lat,
    required double lon,
    required File imageFile,
  }) async {
    try {
      // Create FormData for multipart request, as it includes a file.
      FormData formData = FormData.fromMap({
        'title': title,
        'lat': lat.toString(),
        'lon': lon.toString(),
        // Attach the image file with its original filename.
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split('/').last,
        ),
      });

      // Send a POST request with the multipart form data.
      final response = await _dio.post(
        '', // '' because baseUrl is already set
        data: formData,
        options: Options(
          contentType: 'multipart/form-data', // Explicitly set content type
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        // API response for create should contain the ID of the new entity.
        // We'll try to parse it from various potential JSON structures.
        if (data is Map && data.containsKey('id')) {
          return int.parse(data['id'].toString());
        } else if (data is Map &&
            data.containsKey('success') &&
            data['success'] == true &&
            data.containsKey('id')) {
          return int.parse(data['id'].toString());
        } else {
          // If the response doesn't match expected patterns, return -1 or throw.
          // For now, returning -1 as a fallback for unexpected successful responses.
          return -1;
        }
      } else {
        throw Exception(
            'Failed to create entity: Status Code ${response.statusCode}, Data: ${response.data}');
      }
    } on DioException catch (e) {
      print('Dio error creating entity: ${e.message}, Response: ${e.response?.data}');
      throw Exception('Network or API error creating entity: ${e.message}');
    } catch (e) {
      print('Unexpected error creating entity: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }

  /// Updates an existing geographic entity.
  /// Requires entity ID, updated title, latitude, and longitude.
  /// Optionally accepts a new image file.
  /// Uses PUT request.
  /// Returns [true] on successful update, [false] otherwise.
  Future<bool> updateEntity({
    required int id,
    required String title,
    required double lat,
    required double lon,
    File? imageFile, // Optional image file for update
  }) async {
    try {
      Response response;
      if (imageFile != null) {
        // If an image file is provided, use multipart/form-data.
        FormData formData = FormData.fromMap({
          'id': id.toString(),
          'title': title,
          'lat': lat.toString(),
          'lon': lon.toString(),
          'image': await MultipartFile.fromFile(
            imageFile.path,
            filename: imageFile.path.split('/').last,
          ),
        });
        response = await _dio.put(
          '', // '' because baseUrl is already set
          data: formData,
          options: Options(contentType: 'multipart/form-data'),
        );
      } else {
        // If no image, use x-www-form-urlencoded as specified by API.
        response = await _dio.put(
          '', // '' because baseUrl is already set
          data: {
            'id': id.toString(),
            'title': title,
            'lat': lat.toString(),
            'lon': lon.toString(),
          },
          options: Options(contentType: 'application/x-www-form-urlencoded'),
        );
      }
      return response.statusCode == 200;
    } on DioException catch (e) {
      print('Dio error updating entity: ${e.message}, Response: ${e.response?.data}');
      throw Exception('Network or API error updating entity: ${e.message}');
    } catch (e) {
      print('Unexpected error updating entity: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }

  /// Deletes a geographic entity by its ID.
  /// Uses a POST request with a '_method: "DELETE"' parameter
  /// because the API does not explicitly define a DELETE endpoint.
  /// Returns [true] on successful deletion, [false] otherwise.
  Future<bool> deleteEntity(int id) async {
    try {
      // The API documentation does not explicitly show a DELETE endpoint.
      // A common pattern for APIs that don't directly support DELETE verbs
      // (or when a framework only accepts POST for certain actions)
      // is to send a POST request with a hidden '_method' parameter.
      final response = await _dio.post(
        '', // '' because baseUrl is already set
        data: {
          'id': id.toString(),
          '_method': 'DELETE', // Signal to the server that this POST is a DELETE operation
        },
        options: Options(
          contentType: 'application/x-www-form-urlencoded', // Often used for such simulated DELETEs
        ),
      );

      // Assuming the API returns a 200 OK for successful deletion.
      return response.statusCode == 200;
    } on DioException catch (e) {
      // This is where your 405 error would have been caught if DELETE was attempted directly.
      // Now, it should catch issues related to the POST request, if any.
      print(
          'Dio error deleting entity: ${e.message}, Status: ${e.response?.statusCode}, Response: ${e.response?.data}');
      // Provide more specific feedback if a 405 error persists with POST (unlikely with _method).
      if (e.response?.statusCode == 405) {
        throw Exception(
            'Server does not allow this method for deletion. Please check API specification for delete operation.');
      }
      throw Exception('Network or API error deleting entity: ${e.message}');
    } catch (e) {
      print('Unexpected error deleting entity: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }

  /// Constructs the full URL for an image based on its path.
  /// If the path is already a full URL, it returns it as is.
  String fullImageUrl(String imagePath) {
    if (imagePath.startsWith('http')) {
      return imagePath;
    }
    return imageBaseUrl + imagePath;
  }
}
