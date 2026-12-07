import 'package:flutter/material.dart';

import '../core/api_config.dart';
import '../core/app_theme.dart';
import '../data/api/api_client.dart';
import '../data/api/api_exception.dart';

/// Pantalla 8 (AA4): muestra a qué servidor está conectada la app y permite comprobar
/// la conexión con la API. Sirve para verificar que el APK instalado funciona.
class EstadoServidorScreen extends StatefulWidget {
  const EstadoServidorScreen({super.key, this.cliente});

  /// Cliente HTTP a usar. Si no se indica, se crea uno con la configuración de la app.
  /// Las pruebas envían aquí un cliente simulado.
  final ApiClient? cliente;

  @override
  State<EstadoServidorScreen> createState() => _EstadoServidorScreenState();
}

enum _Resultado { sinProbar, probando, conectado, sinConexion }

class _EstadoServidorScreenState extends State<EstadoServidorScreen> {
  late final ApiClient _cliente;
  late final bool _clientePropio;
  _Resultado _resultado = _Resultado.sinProbar;
  String _detalle = '';

  @override
  void initState() {
    super.initState();
    _clientePropio = widget.cliente == null;
    _cliente =
        widget.cliente ??
        ApiClient(
          baseUrl: ApiConfig.baseUrl,
          tiempoMaximo: ApiConfig.tiempoMaximo,
        );
  }

  @override
  void dispose() {
    // Solo se cierra el cliente que creó esta pantalla.
    if (_clientePropio) _cliente.cerrar();
    super.dispose();
  }

  Future<void> _probar() async {
    setState(() {
      _resultado = _Resultado.probando;
      _detalle = '';
    });
    final cronometro = Stopwatch()..start();
    try {
      final ok = await _cliente.verificarConexion();
      cronometro.stop();
      if (!mounted) return;
      setState(() {
        _resultado = ok ? _Resultado.conectado : _Resultado.sinConexion;
        _detalle = ok
            ? 'La API respondió en ${cronometro.elapsedMilliseconds} ms.'
            : 'El servidor respondió, pero no es la API de SaborPedidos.';
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _resultado = _Resultado.sinConexion;
        _detalle = e.mensajeCompleto;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final probando = _resultado == _Resultado.probando;

    return Scaffold(
      appBar: AppBar(title: const Text('Estado del servidor')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.dns, color: AppColors.primario),
              title: const Text('Dirección de la API'),
              subtitle: Text(_cliente.baseUrl),
            ),
          ),
          const SizedBox(height: 16),
          _ResultadoConexion(resultado: _resultado, detalle: _detalle),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: probando ? null : _probar,
            icon: const Icon(Icons.wifi_tethering),
            label: Text(probando ? 'Probando...' : 'Probar conexión'),
          ),
          const SizedBox(height: 24),
          const Text(
            'Si la prueba falla: revisa que el celular tenga internet, que la API esté '
            'encendida y que el APK se haya generado con la dirección correcta (API_URL).',
            style: TextStyle(color: AppColors.texto),
          ),
        ],
      ),
    );
  }
}

/// Muestra el resultado de la última prueba con un icono, un texto y un color.
class _ResultadoConexion extends StatelessWidget {
  const _ResultadoConexion({required this.resultado, required this.detalle});

  final _Resultado resultado;
  final String detalle;

  @override
  Widget build(BuildContext context) {
    final (icono, color, titulo) = switch (resultado) {
      _Resultado.sinProbar => (
        Icons.help_outline,
        Colors.grey.shade700,
        'Conexión sin probar',
      ),
      _Resultado.probando => (
        Icons.hourglass_top,
        Colors.grey.shade700,
        'Probando la conexión...',
      ),
      _Resultado.conectado => (
        Icons.check_circle,
        Colors.green.shade700,
        'Conectado',
      ),
      _Resultado.sinConexion => (
        Icons.error,
        Colors.red.shade700,
        'Sin conexión',
      ),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, color: color, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              if (detalle.isNotEmpty) Text(detalle),
            ],
          ),
        ),
      ],
    );
  }
}
