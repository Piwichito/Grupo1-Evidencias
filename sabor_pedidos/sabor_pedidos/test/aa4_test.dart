// Pruebas AA4 (app móvil): manejo de excepciones de red y pantalla "Estado del servidor".
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sabor_pedidos/data/api/api_client.dart';
import 'package:sabor_pedidos/data/api/api_exception.dart';
import 'package:sabor_pedidos/screens/estado_servidor_screen.dart';

/// Simula un fallo de red que no es ClientException (por ejemplo, un error de certificado).
class _FalloDeRed implements Exception {}

http.Response _json(Object cuerpo, int codigo) => http.Response.bytes(
  utf8.encode(jsonEncode(cuerpo)),
  codigo,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

ApiClient _cliente(MockClient mock) => ApiClient(
  baseUrl: 'http://servidor.test',
  cliente: mock,
  tiempoMaximo: const Duration(seconds: 5),
);

Future<void> _abrirPantalla(WidgetTester tester, ApiClient cliente) async {
  await tester.pumpWidget(
    MaterialApp(home: EstadoServidorScreen(cliente: cliente)),
  );
}

void main() {
  group('ApiClient (AA4)', () {
    test('un fallo de red desconocido se convierte en ApiException', () async {
      final api = _cliente(MockClient((req) async => throw _FalloDeRed()));
      await expectLater(api.get('/api/productos'), throwsA(isA<ApiException>()));
    });

    test('verificarConexion consulta /api/health y devuelve true si responde "ok"', () async {
      late Uri llamada;
      final api = _cliente(
        MockClient((req) async {
          llamada = req.url;
          return _json({'estado': 'ok'}, 200);
        }),
      );
      expect(await api.verificarConexion(), isTrue);
      expect(llamada.path, '/api/health');
    });

    test('verificarConexion devuelve false si la respuesta no es la esperada', () async {
      final api = _cliente(MockClient((req) async => _json({'hola': 1}, 200)));
      expect(await api.verificarConexion(), isFalse);
    });
  });

  group('Pantalla Estado del servidor (AA4)', () {
    testWidgets('muestra la dirección de la API y "Conectado" si la API responde', (
      tester,
    ) async {
      await _abrirPantalla(
        tester,
        _cliente(MockClient((req) async => _json({'estado': 'ok'}, 200))),
      );
      expect(find.text('http://servidor.test'), findsOneWidget);
      expect(find.text('Conexión sin probar'), findsOneWidget);

      await tester.tap(find.text('Probar conexión'));
      await tester.pumpAndSettle();

      expect(find.text('Conectado'), findsOneWidget);
    });

    testWidgets('muestra "Sin conexión" y el motivo si la API no responde', (
      tester,
    ) async {
      await _abrirPantalla(
        tester,
        _cliente(
          MockClient((req) async => throw http.ClientException('sin red')),
        ),
      );

      await tester.tap(find.text('Probar conexión'));
      await tester.pumpAndSettle();

      expect(find.text('Sin conexión'), findsOneWidget);
      expect(find.textContaining('No se pudo conectar'), findsOneWidget);
    });
  });
}
