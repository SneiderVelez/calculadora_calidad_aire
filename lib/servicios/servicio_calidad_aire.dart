import 'dart:convert';
import 'package:http/http.dart' as http;
import '../modelos/modelo_calidad_aire.dart';

class ServicioCalidadAire {
  final http.Client _cliente;

  ServicioCalidadAire({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  Future<ModeloCalidadAire> obtenerCalidadAire({
    required double latitud,
    required double longitud,
    required String fecha,
  }) async {
    final url = Uri.parse(
      'https://air-quality-api.open-meteo.com/v1/air-quality'
      '?latitude=$latitud'
      '&longitude=$longitud'
      '&hourly=pm2_5'
      '&start_date=$fecha'
      '&end_date=$fecha',
    );

    try {
      final respuesta = await _cliente.get(url);

      if (respuesta.statusCode == 200) {
        final Map<String, dynamic> jsonDecodificado = json.decode(respuesta.body);
        return ModeloCalidadAire.desdeJson(jsonDecodificado);
      } else {
        throw Exception(
          'Error HTTP ${respuesta.statusCode} al obtener datos de Open-Meteo',
        );
      }
    } catch (e) {
      throw Exception('Excepción al conectar con la API: $e');
    }
  }
}
