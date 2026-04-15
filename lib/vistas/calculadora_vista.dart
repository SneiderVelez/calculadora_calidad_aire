import 'package:flutter/material.dart';
import '../controladores/controlador_calidad_aire.dart';

class CalculadoraVista extends StatefulWidget {
  const CalculadoraVista({super.key});

  @override
  State<CalculadoraVista> createState() => _CalculadoraVistaState();
}

class _CalculadoraVistaState extends State<CalculadoraVista> {
  final ControladorCalidadAire _controlador = ControladorCalidadAire();

  final _llaveFormulario = GlobalKey<FormState>();

  final TextEditingController _controladorFecha = TextEditingController();
  final TextEditingController _controladorHoras = TextEditingController();

  String? _ciudadSeleccionada;

  final List<String> _ciudades = [
    'Medellín',
    'Bogotá',
    'Cali',
    'Barranquilla',
    'Cartagena'
  ];

  @override
  void dispose() {
    _controladorFecha.dispose();
    _controladorHoras.dispose();
    _controlador.dispose();
    super.dispose();
  }

  void _calcular() {
    if (_llaveFormulario.currentState!.validate()) {
      if (_ciudadSeleccionada == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor, selecciona una ciudad')),
        );
        return;
      }
      
      _controlador.calcularRiesgo(
        ciudad: _ciudadSeleccionada!,
        fecha: _controladorFecha.text,
        horasExposicion: int.parse(_controladorHoras.text),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora de calidad de aire'),
        centerTitle: true,
        backgroundColor: Colors.lightBlue[300],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _llaveFormulario,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Selecciona la ciudad',
                  border: OutlineInputBorder(),
                ),
                value: _ciudadSeleccionada,
                items: _ciudades.map((ciudad) {
                  return DropdownMenuItem<String>(
                    value: ciudad,
                    child: Text(ciudad),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    _ciudadSeleccionada = valor;
                  });
                },
                validator: (valor) => valor == null ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _controladorFecha,
                decoration: const InputDecoration(
                  labelText: 'Fecha (YYYY-MM-DD)',
                  border: OutlineInputBorder(),
                  hintText: 'Ej. 2025-10-07',
                ),
                keyboardType: TextInputType.datetime,
                validator: (valor) {
                  if (valor == null || valor.isEmpty) {
                    return 'Ingresa una fecha válida';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _controladorHoras,
                decoration: const InputDecoration(
                  labelText: 'Horas de exposición diaria',
                  border: OutlineInputBorder(),
                  hintText: 'Ej. 8',
                ),
                keyboardType: TextInputType.number,
                validator: (valor) {
                  if (valor == null || valor.isEmpty) {
                    return 'Ingresa las horas de exposición';
                  }
                  if (int.tryParse(valor) == null) {
                    return 'Debe ser un número válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _calcular,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.lightBlue[300],
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'Calcular Nivel de Riesgo',
                  style: TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 32),

              ListenableBuilder(
                listenable: _controlador,
                builder: (context, _) {
                  if (_controlador.estaCargando) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (_controlador.mensajeError != null) {
                    return Text(
                      _controlador.mensajeError!,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                      textAlign: TextAlign.center,
                    );
                  }

                  if (_controlador.nivelRiesgo.isNotEmpty) {
                    Color colorRiesgo;
                    if (_controlador.nivelRiesgo == "Bajo") {
                      colorRiesgo = Colors.green;
                    } else if (_controlador.nivelRiesgo == "Moderado") {
                      colorRiesgo = Colors.orange;
                    } else {
                      colorRiesgo = Colors.red;
                    }

                    return Column(
                      children: [
                        const Text(
                          'RESULTADOS:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Índice de Exposición: ${_controlador.indiceExposicion.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 18),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Nivel de Riesgo: ${_controlador.nivelRiesgo}',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: colorRiesgo,
                          ),
                        ),
                      ],
                    );
                  }

                  return const Text(
                    'Llena los datos y presiona el botón para calcular.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
