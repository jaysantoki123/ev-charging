const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'voltnetwork_ujjwal_super_secret_jwt_key_2026';

/**
 * Sign a new JWT token for a user.
 * Payload includes id, email, role.
 */
exports.signToken = (user) => {
  return jwt.sign(
    {
      id: user.id,
      email: user.email,
      role: user.role,
    },
    JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
  );
};

/**
 * Extract token from request:
 * 1. Authorization: Bearer <token> (case-insensitive)
 * 2. x-access-token header
 * 3. query parameter ?token=<token>
 * 4. Authorization: <raw token starting with eyJ>
 */
function extractToken(req) {
  const authHeader = (req.headers['authorization'] || req.headers['Authorization'] || '').trim();
  if (authHeader) {
    const bearerMatch = authHeader.match(/^Bearer\s+(.+)$/i);
    if (bearerMatch) return bearerMatch[1].trim();
    if (authHeader.startsWith('eyJ')) return authHeader;
  }
  if (req.headers['x-access-token']) {
    return String(req.headers['x-access-token']).trim();
  }
  if (req.query && req.query.token) {
    return String(req.query.token).trim();
  }
  return null;
}

/**
 * Strict authentication middleware.
 * Returns 401 if token is missing or invalid.
 */
exports.authenticateToken = (req, res, next) => {
  const token = extractToken(req);

  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'Access denied. No JWT token provided.',
    });
  }

  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = decoded;
    req.token = token;
    next();
  } catch (err) {
    return res.status(401).json({
      success: false,
      message: err.name === 'TokenExpiredError'
          ? 'JWT token expired. Please log in again or refresh token.'
          : 'Invalid JWT token.',
      expired: err.name === 'TokenExpiredError',
    });
  }
};

/**
 * Optional authentication middleware.
 * If token is present and valid, attaches req.user without rejecting unauthenticated requests.
 */
exports.optionalAuth = (req, res, next) => {
  const token = extractToken(req);
  if (token) {
    try {
      const decoded = jwt.verify(token, JWT_SECRET);
      req.user = decoded;
      req.token = token;
    } catch (_) {
      // Ignore invalid token on optional routes
    }
  }
  next();
};

exports.JWT_SECRET = JWT_SECRET;
