// Pruebas de la Evidencia 3 (AA3): regresiones de los errores corregidos y pruebas no funcionales.
const request = require('supertest');
const { crearEntorno, producto } = require('./helpers');

let env;
let app;
let ceviche;

beforeEach(async () => {
  env = await crearEntorno();
  app = env.app;
  ceviche = await producto(env.productoRepo, 'Ceviche clásico');
});

const pedidoNuevo = (rol = 'mozo') =>
  request(app).post('/api/pedidos').set('X-Rol', rol).send({ mesa: 4, items: [{ productoId: ceviche.id, cantidad: 1 }] });

const cambiar = (id, rol, estado) =>
  request(app).patch(`/api/pedidos/${id}/estado`).set('X-Rol', rol).send({ estado });

// ---------- Regresiones: errores corregidos en AA3 ----------

describe('Corrección AA3: reglas de anulación', () => {
  test('el mozo no puede anular un pedido que ya está en preparación (403)', async () => {
    const { body: p } = await pedidoNuevo();
    await cambiar(p.id, 'cocinero', 'en_preparacion');
    const r = await cambiar(p.id, 'mozo', 'anulado');
    expect(r.status).toBe(403);
  });

  test('el administrador sí puede anular un pedido en preparación', async () => {
    const { body: p } = await pedidoNuevo();
    await cambiar(p.id, 'cocinero', 'en_preparacion');
    const r = await cambiar(p.id, 'administrador', 'anulado');
    expect(r.status).toBe(200);
    expect(r.body.estado).toBe('anulado');
  });
});

describe('Corrección AA3: fechas con el reloj de la aplicación', () => {
  test('actualizadoEn se toma del reloj inyectado, no de la hora real del servidor', async () => {
    const { body: p } = await pedidoNuevo();
    const r = await cambiar(p.id, 'cocinero', 'en_preparacion');
    expect(r.body.actualizadoEn).toBe('2026-11-08T15:00:00.000Z');
  });
});

// ---------- Mejora AA3: historial de estados (actualización del modelo) ----------

describe('Mejora AA3: historial de estados', () => {
  test('cada cambio queda registrado con el rol que lo hizo', async () => {
    const { body: p } = await pedidoNuevo();
    expect(p.historial).toEqual([{ estado: 'recibido', rol: 'mozo', fecha: '2026-11-08T15:00:00.000Z' }]);
    await cambiar(p.id, 'cocinero', 'en_preparacion');
    const r = await cambiar(p.id, 'cocinero', 'listo');
    expect(r.body.historial.map((h) => [h.estado, h.rol])).toEqual([
      ['recibido', 'mozo'],
      ['en_preparacion', 'cocinero'],
      ['listo', 'cocinero'],
    ]);
  });
});

// ---------- Pruebas de concurrencia ----------

describe('Concurrencia (pruebas no funcionales de fiabilidad)', () => {
  test('dos cambios simultáneos sobre el mismo pedido: uno gana y el otro recibe 409', async () => {
    const { body: p } = await pedidoNuevo();
    const [a, b] = await Promise.all([cambiar(p.id, 'cocinero', 'en_preparacion'), cambiar(p.id, 'administrador', 'en_preparacion')]);
    expect([a.status, b.status].sort()).toEqual([200, 409]);
    const final = await request(app).get(`/api/pedidos/${p.id}`);
    expect(final.body.historial).toHaveLength(2);
  });
});

// ---------- Pruebas no funcionales ----------

describe('No funcional: rendimiento', () => {
  test('la carta responde en menos de 100 ms de promedio (50 peticiones seguidas)', async () => {
    const inicio = process.hrtime.bigint();
    for (let i = 0; i < 50; i++) {
      const r = await request(app).get('/api/productos');
      expect(r.status).toBe(200);
    }
    const promedioMs = Number(process.hrtime.bigint() - inicio) / 1e6 / 50;
    expect(promedioMs).toBeLessThan(100);
  });
});

describe('No funcional: seguridad', () => {
  test('envía cabeceras de protección y no revela la tecnología del servidor', async () => {
    const r = await request(app).get('/api/health');
    expect(r.headers['x-content-type-options']).toBe('nosniff');
    expect(r.headers['x-powered-by']).toBeUndefined();
  });

  test('rechaza un cuerpo de más de 100 KB (413)', async () => {
    const grande = { mesa: 1, cliente: 'x'.repeat(200 * 1024), items: [] };
    const r = await request(app).post('/api/pedidos').set('X-Rol', 'mozo').send(grande);
    expect(r.status).toBe(413);
  });

  test('un rol que no existe no puede crear pedidos (401)', async () => {
    expect((await pedidoNuevo('hacker')).status).toBe(401);
  });
});

describe('No funcional: disponibilidad y compatibilidad', () => {
  test('el endpoint de salud responde 200 con estado ok', async () => {
    const r = await request(app).get('/api/health');
    expect(r.status).toBe(200);
    expect(r.body.estado).toBe('ok');
  });

  test('responde a peticiones de otros orígenes (CORS) para la app web y móvil', async () => {
    const r = await request(app).get('/api/productos').set('Origin', 'http://localhost:8080');
    expect(r.headers['access-control-allow-origin']).toBe('*');
  });
});
