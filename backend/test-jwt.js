/**
 * Comprehensive JWT Verification Script for VoltNetwork
 * Secret: voltnetwork_ujjwal_super_secret_jwt_key_2026
 */
require('dotenv').config();
const jwt = require('jsonwebtoken');
const {
  signToken,
  verifyJwt,
  authenticateToken,
  optionalAuth,
  JWT_SECRET,
  JWT_ISSUER,
  JWT_AUDIENCE,
} = require('./middleware/authMiddleware');

console.log('================================================================');
console.log('       VoltNetwork Real JWT Verification Test Suite');
console.log('================================================================');
console.log('Configured JWT_SECRET :', JWT_SECRET);
console.log('Configured JWT_ISSUER :', JWT_ISSUER);
console.log('Configured AUDIENCE   :', JWT_AUDIENCE);
console.log('----------------------------------------------------------------');

let passed = 0;
let total = 0;

function assert(description, condition) {
  total++;
  if (condition) {
    console.log(`  [PASS] #${total} ${description}`);
    passed++;
  } else {
    console.error(`  [FAIL] #${total} ${description}`);
  }
}

// ─── Test 1: Generate Standard JWT Token ───
const testUser = {
  id: 1,
  name: 'Ujjwal Ramani',
  email: 'ujwal@mku.ac.in',
  role: 'driver',
};

const token = signToken(testUser);
assert('Token generated as non-empty string starting with eyJ', typeof token === 'string' && token.startsWith('eyJ'));

// ─── Test 2: Verify and Decode Claims ───
const decoded = verifyJwt(token);
assert('Decoded payload has correct user id', decoded.id === 1);
assert('Decoded payload has correct email', decoded.email === 'ujwal@mku.ac.in');
assert('Decoded payload has correct role', decoded.role === 'driver');
assert('Decoded payload has correct name', decoded.name === 'Ujjwal Ramani');
assert('Decoded payload has issuer claim', decoded.iss === JWT_ISSUER);
assert('Decoded payload has audience claim', decoded.aud === JWT_AUDIENCE);
assert('Decoded payload has subject claim', decoded.sub === '1');
assert('Token has future expiration date', decoded.exp > Math.floor(Date.now() / 1000));

// ─── Test 3: Rejection with Tampered Secret ───
let tamperedCaught = false;
try {
  jwt.verify(token, 'wrong_fake_secret_key_12345');
} catch (err) {
  tamperedCaught = true;
}
assert('Tampered/Wrong secret token is strictly rejected', tamperedCaught);

// ─── Test 4: Middleware Header Extraction ───
function mockReqRes(headers = {}, query = {}) {
  const req = { headers, query };
  let status = 200;
  let body = null;
  const res = {
    status(s) { status = s; return this; },
    json(b) { body = b; return this; },
  };
  return { req, res, getStatus: () => status, getBody: () => body };
}

// 4a: Standard Bearer Header
const h1 = mockReqRes({ authorization: `Bearer ${token}` });
let nextCalled1 = false;
authenticateToken(h1.req, h1.res, () => { nextCalled1 = true; });
assert('Authorization: Bearer <token> accepted by middleware', nextCalled1 && h1.req.user?.id === 1);

// 4b: Case-insensitive lowercase "bearer"
const h2 = mockReqRes({ authorization: `bearer ${token}` });
let nextCalled2 = false;
authenticateToken(h2.req, h2.res, () => { nextCalled2 = true; });
assert('authorization: bearer <token> (lowercase) accepted', nextCalled2 && h2.req.user?.id === 1);

// 4c: x-access-token header
const h3 = mockReqRes({ 'x-access-token': token });
let nextCalled3 = false;
authenticateToken(h3.req, h3.res, () => { nextCalled3 = true; });
assert('x-access-token header accepted', nextCalled3 && h3.req.user?.id === 1);

// 4d: Query parameter ?token=
const h4 = mockReqRes({}, { token });
let nextCalled4 = false;
authenticateToken(h4.req, h4.res, () => { nextCalled4 = true; });
assert('Query parameter ?token= accepted', nextCalled4 && h4.req.user?.id === 1);

// 4e: Raw token header without Bearer prefix
const h5 = mockReqRes({ authorization: token });
let nextCalled5 = false;
authenticateToken(h5.req, h5.res, () => { nextCalled5 = true; });
assert('Raw token in Authorization header accepted', nextCalled5 && h5.req.user?.id === 1);

// ─── Test 5: Middleware Error Handling ───
// 5a: Missing token returns 401
const h6 = mockReqRes({});
let nextCalled6 = false;
authenticateToken(h6.req, h6.res, () => { nextCalled6 = true; });
assert('Missing token returns 401 status', !nextCalled6 && h6.getStatus() === 401);
assert('Missing token returns NO_TOKEN code', h6.getBody()?.code === 'NO_TOKEN');

// 5b: Invalid/Malformed token returns 401
const h7 = mockReqRes({ authorization: 'Bearer invalid.bogus.token' });
let nextCalled7 = false;
authenticateToken(h7.req, h7.res, () => { nextCalled7 = true; });
assert('Malformed token returns 401 status', !nextCalled7 && h7.getStatus() === 401);
assert('Malformed token returns INVALID_TOKEN code', h7.getBody()?.code === 'INVALID_TOKEN');

// ─── Test 6: Optional Auth Middleware ───
const opt1 = mockReqRes({ authorization: `Bearer ${token}` });
optionalAuth(opt1.req, opt1.res, () => {});
assert('optionalAuth populates req.user when valid token present', opt1.req.user?.id === 1);

const opt2 = mockReqRes({});
optionalAuth(opt2.req, opt2.res, () => {});
assert('optionalAuth does not fail when token absent', opt2.req.user === undefined);

// ─── Summary ───
console.log('----------------------------------------------------------------');
console.log(`Results: ${passed} / ${total} tests passed.`);
if (passed === total) {
  console.log('STATUS: REAL JWT SYSTEM IS 100% PERFECT AND FULLY OPERATIONAL!');
  process.exit(0);
} else {
  console.error('STATUS: SOME TESTS FAILED.');
  process.exit(1);
}
