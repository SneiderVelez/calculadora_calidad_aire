import 'package:flutter/material.dart';
import '../modelos/modelo_calidad_aire.dart';
import '../servicios/servicio_calidad_aire.dart';

class ControladorCalidadAire extends ChangeNotifier {
  final ServicioCalidadAire _servicioCalidadAire;

  bool estaCargando = false;
  String? mensajeError;
  ModeloCalidadAire? modeloCalidad;
  double indiceExposicion = 0.0;
  String nivelRiesgo = "";

  ControladorCalidadAire({ServicioCalidadAire? servicio})
      : _servicioCalidadAire = servicio ?? ServicioCalidadAire();

  final Map<String, Map<String, double>> ubicacionesCiudades = {
    'Medellín': {'lat': 6.2442, 'lng': -75.5812},
    'Bogotá': {'lat': 4.6097, 'lng': -74.0817},
    'Cali': {'lat': 3.4516, 'lng': -76.5320},
    'Barranquilla': {'lat': 10.9685, 'lng': -74.7813},
    'Cartagena': {'lat': 10.3997, 'lng': -75.5144},
  };

  Future<void> calcularRiesgo({
    required String ciudad,
    required String fecha,
    required int horasExposicion,
  }) async {
    estaCargando = true;
    mensajeError = null;
    notifyListeners();

    final coordenadas = ubicacionesCiudades[ciudad];
    
    if (coordenadas == null) {
      estaCargando = false;
      mensajeError = 'Ciudad no soportada';
      notifyListeners();
      return;
    }

    try {
      modeloCalidad = await _servicioCalidadAire.obtenerCalidadAire(
        latitud: coordenadas['lat']!,
        longitud: coordenadas['lng']!,
        fecha: fecha,
      );

      indiceExposicion = modeloCalidad!.promedioDiarioPm25 * horasExposicion;

      if (indiceExposicion < 100) {
        nivelRiesgo = "Bajo";
      } else if (indiceExposicion >= 100 && indiceExposicion <= 200) {
        nivelRiesgo = "Moderado";
      } else {
        nivelRiesgo = "Alto";
      }

    } catch (e) {
      mensajeError = "Ocurrió un error: ${e.toString()}";
    } finally {
      estaCargando = false;
      notifyListeners();
    }
  }
}
