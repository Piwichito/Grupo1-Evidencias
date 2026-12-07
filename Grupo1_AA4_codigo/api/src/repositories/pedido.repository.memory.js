// Repositorio de pedidos en memoria (pruebas y modo "demo").
const { generarId } = require('../utils/helpers');

// Las fechas se guardan como texto ISO, igual que en la respuesta de la API.
const aIso = (f) => (f instanceof Date ? f.toISOString() : f);
const copiar = (p) => ({
  ...p,
  items: p.items.map((i) => ({ ...i })),
  historial: p.historial.map((h) => ({ ...h })),
});

class PedidoRepositoryMemory {
  constructor() {
    this.pedidos = [];
    this.secuencia = 0;
  }

  // Más recientes primero, igual que en la versión con MongoDB.
  async listar({ estado } = {}) {
    return this.pedidos
      .filter((p) => !estado || p.estado === estado)
      .sort((a, b) => b.numero - a.numero)
      .map(copiar);
  }

  async buscarPorId(id) {
    const p = this.pedidos.find((x) => x.id === id);
    return p ? copiar(p) : null;
  }

  async crear(datos) {
    const { fecha, ...resto } = datos;
    const ahora = aIso(fecha);
    const pedido = {
      id: generarId(),
      numero: ++this.secuencia,
      ...resto,
      historial: resto.historial.map((h) => ({ ...h, fecha: aIso(h.fecha) })),
      creadoEn: ahora,
      actualizadoEn: ahora,
    };
    this.pedidos.push(pedido);
    return copiar(pedido);
  }

  // Solo cambia el estado si el pedido sigue en "estadoEsperado". Devuelve null si no.
  // Corrección AA3: usa la fecha del reloj de la aplicación (antes usaba la hora real del servidor).
  async actualizarEstado({ id, estadoEsperado, nuevoEstado, rol, fecha }) {
    const p = this.pedidos.find((x) => x.id === id && x.estado === estadoEsperado);
    if (!p) return null;
    p.estado = nuevoEstado;
    p.actualizadoEn = aIso(fecha);
    p.historial.push({ estado: nuevoEstado, rol, fecha: aIso(fecha) });
    return copiar(p);
  }
}

module.exports = { PedidoRepositoryMemory };
