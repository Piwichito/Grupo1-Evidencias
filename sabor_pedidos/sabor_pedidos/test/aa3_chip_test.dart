// Pruebas AA3 (app móvil): el chip de estado muestra un icono distinto para cada estado.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_pedidos/models/estado_pedido.dart';
import 'package:sabor_pedidos/widgets/estado_chip.dart';

void main() {
  group('Chip de estado con icono (AA3)', () {
    test('cada estado tiene un icono distinto', () {
      final iconos = EstadoPedido.values.map(EstadoChip.iconoDe).toSet();
      expect(iconos.length, EstadoPedido.values.length);
    });

    testWidgets('muestra la etiqueta y el icono del estado', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: EstadoChip(estado: EstadoPedido.listo)),
        ),
      );
      expect(find.text('Listo'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });
  });
}
