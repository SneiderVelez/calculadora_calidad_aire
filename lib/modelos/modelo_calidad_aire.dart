class ModeloCalidadAire {
  final List<String> tiempo;
  final List<double> pm25;

  ModeloCalidadAire({
    required this.tiempo,
    required this.pm25,
  });

  factory ModeloCalidadAire.desdeJson(Map<String, dynamic> json) {
    if (json['hourly'] == null) {
      throw Exception('El campo "hourly" no vino en la respuesta de la API');
    }

    final porHora = json['hourly'] as Map<String, dynamic>;
    
    final tiempoParseado = List<String>.from(porHora['time'] ?? []);
    final pm25Parseado = (porHora['pm2_5'] as List<dynamic>?)?.map((e) {
      if (e == null) return 0.0;
      return (e as num).toDouble();
    }).toList() ?? [];

    return ModeloCalidadAire(
      tiempo: tiempoParseado,
      pm25: pm25Parseado,
    );
  }

  double get promedioDiarioPm25 {
    if (pm25.isEmpty) return 0.0;

    final valoresValidos = pm25.where((val) => val > 0).toList();
    if (valoresValidos.isEmpty) return 0.0;

    final suma = valoresValidos.reduce((valor, elemento) => valor + elemento);
    return suma / valoresValidos.length;
  }
}
