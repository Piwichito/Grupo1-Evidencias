import 'estado_pedido.dart';

/// Tipos de usuario del sistema (según el Caso 03).
enum Rol {
  mozo('Mozo'),
  cocinero('Cocinero'),
  administrador('Administrador');

  const Rol(this.etiqueta);

  /// Texto que se muestra en pantalla.
  final String etiqueta;

  /// Valor que se envía a la API en el encabezado X-Rol.
  String get valorApi => name;

  /// El mozo y el administrador pueden registrar pedidos nuevos.
  bool get puedeCrearPedidos => this != Rol.cocinero;

  /// Anulación (regla AA3, igual que en la API): el administrador puede anular
  /// cualquier pedido abierto; el mozo solo uno recién recibido; el cocinero ninguno.
  bool puedeAnularDesde(EstadoPedido actual) {
    if (this == Rol.administrador) {
      return actual != EstadoPedido.entregado && actual != EstadoPedido.anulado;
    }
    if (this == Rol.mozo) return actual == EstadoPedido.recibido;
    return false;
  }

  /// Indica si este rol puede cambiar un pedido que está en [actual]
  /// hacia el siguiente estado.
  /// - Cocinero: recibido -> en preparación -> listo.
  /// - Mozo: listo -> entregado.
  /// - Administrador: cualquier avance.
  bool puedeAvanzarDesde(EstadoPedido actual) {
    if (this == Rol.administrador) return actual.siguiente != null;
    if (this == Rol.cocinero) {
      return actual == EstadoPedido.recibido ||
          actual == EstadoPedido.enPreparacion;
    }
    // Mozo
    return actual == EstadoPedido.listo;
  }
}
