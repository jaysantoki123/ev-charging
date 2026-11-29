require('dotenv').config();
const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'voltnetwork_ujjwal_super_secret_jwt_key_2026';
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || '7d';
const JWT_ISSUER = 'voltnetwork-api';
const JWT_AUDIENCE = 'voltnetwork-app';

/**
 * Sign a standard, secure JWT token for a user.
 * Payload includes id, email, role, and name.
 */
exports.signToken = (user) => {
  return jwt.sign(
    {
      id: user.id,
      email: user.email,
      role: user.role,
      name: user.name || '',
    },
    JWT_SECRET,
    {
      expiresIn: JWT_EXPIRES_IN,
      algorithm: 'HS256',
      issuer: JWT_ISSUER,
      audience: JWT_AUDIENCE,
      subject: String(user.id),
    }
  );
};

/**
 * Verify a JWT token and return the decoded payload.
 */
exports.verifyJwt = (token) => {
  try {
    return jwt.verify(token, JWT_SECRET, {
      algorithms: ['HS256'],
      issuer: JWT_ISSUER,
      audience: JWT_AUDIENCE,
    });
  } catch (e1) {
    if (e1.name === 'TokenExpiredError') throw e1;
    // Fallback verification without issuer/audience check for backwards compatibility
    return jwt.verify(token, JWT_SECRET, { algorithms: ['HS256'] });
  }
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
      code: 'NO_TOKEN',
      message: 'Access denied. No JWT token provided.',
    });
  }

  try {
    const decoded = exports.verifyJwt(token);
    req.user = decoded;
    req.token = token;
    next();
  } catch (err) {
    const isExpired = err.name === 'TokenExpiredError';
    return res.status(401).json({
      success: false,
      code: isExpired ? 'TOKEN_EXPIRED' : 'INVALID_TOKEN',
      message: isExpired
          ? 'JWT token expired. Please log in again or refresh token.'
          : 'Invalid or malformed JWT token.',
      expired: isExpired,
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
      const decoded = exports.verifyJwt(token);
      req.user = decoded;
      req.token = token;
    } catch (_) {
      // Ignore invalid token on optional routes
    }
  }
  next();
};

exports.JWT_SECRET = JWT_SECRET;
exports.JWT_ISSUER = JWT_ISSUER;
exports.JWT_AUDIENCE = JWT_AUDIENCE;
