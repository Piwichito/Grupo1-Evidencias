// Lee el rol del usuario desde el encabezado "X-Rol" (mozo | cocinero | administrador).
// Es una simplificación académica: en una versión real se usaría autenticación (por ejemplo JWT).
// Corrección AA3: si falta el rol o no es válido, la respuesta es 401 (no autenticado), no 400.
const { ROLES } = require('../utils/estados');
const { noAutenticado } = require('../utils/errors');

module.exports = (req, res, next) => {
  const rol = String(req.header('x-rol') || '').toLowerCase();
  if (!ROLES.includes(rol)) {
    return next(noAutenticado('Debes indicar tu rol en el encabezado X-Rol', [`Valores válidos: ${ROLES.join(', ')}`]));
  }
  req.rol = rol;
  next();
};
