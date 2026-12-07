// Pruebas AA3 (app móvil): reglas de anulación, iguales a las de la API.
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_pedidos/models/estado_pedido.dart';
import 'package:sabor_pedidos/models/rol.dart';

void main() {
  group('Reglas de anulación (AA3, igual que la API)', () {
    test('el mozo solo anula pedidos recién recibidos', () {
      expect(Rol.mozo.puedeAnularDesde(EstadoPedido.recibido), isTrue);
      expect(Rol.mozo.puedeAnularDesde(EstadoPedido.enPreparacion), isFalse);
      expect(Rol.mozo.puedeAnularDesde(EstadoPedido.listo), isFalse);
    });

    test('el administrador anula cualquier pedido abierto', () {
      expect(Rol.administrador.puedeAnularDesde(EstadoPedido.enPreparacion), isTrue);
      expect(Rol.administrador.puedeAnularDesde(EstadoPedido.listo), isTrue);
      expect(Rol.administrador.puedeAnularDesde(EstadoPedido.entregado), isFalse);
      expect(Rol.administrador.puedeAnularDesde(EstadoPedido.anulado), isFalse);
    });

    test('el cocinero nunca anula', () {
      for (final estado in EstadoPedido.values) {
        expect(Rol.cocinero.puedeAnularDesde(estado), isFalse);
      }
    });
  });
}
