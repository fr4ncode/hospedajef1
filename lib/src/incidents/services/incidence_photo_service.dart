import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:hospedaje_f1/src/auth/services/auth_service.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime_type/mime_type.dart';
import 'package:hospedaje_f1/api.dart'; 

class IncidentPhotoService {
  static const String _baseUrl = '${Api.baseUrl}/api/v1/incident-photo';

  static Future<bool> uploadIncidentPhoto({
    required int incidentId,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    try {
      final token = await AuthService().getToken();
      if (token == null || token.isEmpty) {
        print('Error: Token no disponible o vacío.');
        return false;
      }

      final mimeType = mime(fileName);
      if (mimeType == null) {
        print('Error: Tipo de archivo no reconocido');
        return false;
      }

      final mimeData = mimeType.split('/');
      final fileType = mimeData[0];
      final fileSubtype = mimeData[1];

      var request = http.MultipartRequest('POST', Uri.parse(_baseUrl));
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['incidentId'] = incidentId.toString();

      var multipartFile = http.MultipartFile.fromBytes(
        'imageUrl',
        imageBytes,
        filename: fileName,
        contentType: MediaType(fileType, fileSubtype),
      );
      request.files.add(multipartFile);

      var response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print('Response status: ${response.statusCode}');
      print('Response body: $responseBody');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Foto de incidencia subida con éxito');
        return true;
      } else {
        print('Error al subir foto de incidencia: ${response.statusCode}');
        print('Error Response body: $responseBody');
        return false;
      }
    } catch (e) {
      print('Error al hacer la solicitud: $e');
      return false;
    }
  }
}