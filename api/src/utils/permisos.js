// Permisos por rol. Replican las reglas de la app móvil (clase Rol en Dart).
const { ESTADOS } = require('./estados');

// Mozo y administrador pueden registrar pedidos.
const puedeCrearPedidos = (rol) => rol !== 'cocinero';

// Solo el administrador gestiona la carta.
const puedeGestionarCarta = (rol) => rol === 'administrador';

// ¿Puede este rol cambiar un pedido de "actual" a "nuevo"?
// (La validez del flujo se comprueba aparte, en el servicio.)
function puedeCambiarEstado(rol, actual, nuevo) {
  // Anular (corrección AA3): el administrador puede anular cualquier pedido abierto;
  // el mozo solo puede anular un pedido recién recibido, antes de que cocina lo empiece.
  if (nuevo === ESTADOS.ANULADO) {
    if (rol === 'administrador') return true;
    if (rol === 'mozo') return actual === ESTADOS.RECIBIDO;
    return false;
  }
  if (rol === 'administrador') return true;
  if (rol === 'cocinero') {
    return (
      (actual === ESTADOS.RECIBIDO && nuevo === ESTADOS.EN_PREPARACION) ||
      (actual === ESTADOS.EN_PREPARACION && nuevo === ESTADOS.LISTO)
    );
  }
  // Mozo: solo entrega pedidos listos.
  return actual === ESTADOS.LISTO && nuevo === ESTADOS.ENTREGADO;
}

module.exports = { puedeCrearPedidos, puedeGestionarCarta, puedeCambiarEstado };
