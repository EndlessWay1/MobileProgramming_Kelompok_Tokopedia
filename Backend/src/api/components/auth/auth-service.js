import crypto from 'crypto';
import { promisify } from 'util';

import dbExports from '../../../models/index.js';

const { Users } = dbExports;

const scrypt = promisify(crypto.scrypt);

const TOKEN_TTL_SECONDS = 7 * 24 * 3600; 
const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

class AuthError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

const hashPassword = async (password) => {
  const salt = crypto.randomBytes(16);
  const hash = await scrypt(password, salt, 64);
  return `${salt.toString('hex')}:${hash.toString('hex')}`;
};

const checkPassword = async (password, stored) => {
  const [saltHex, hashHex] = String(stored).split(':');
  const expected = Buffer.from(hashHex || '', 'hex');
  const hash = await scrypt(password, Buffer.from(saltHex || '', 'hex'), 64);
  return expected.length === hash.length && crypto.timingSafeEqual(hash, expected);
};

const getSecret = () => {
  if (!process.env.JWT_SECRET) {
    throw new Error('JWT_SECRET belum diatur di environment');
  }
  return process.env.JWT_SECRET;
};

const encode = (obj) => Buffer.from(JSON.stringify(obj)).toString('base64url');

const sign = (data) =>
  crypto.createHmac('sha256', getSecret()).update(data).digest();

const signToken = (userId) => {
  const header = encode({ alg: 'HS256', typ: 'JWT' });
  const payload = encode({
    id: String(userId),
    exp: Math.floor(Date.now() / 1000) + TOKEN_TTL_SECONDS,
  });
  const signature = sign(`${header}.${payload}`).toString('base64url');
  return `${header}.${payload}.${signature}`;
};

const verifyToken = (token) => {
  const parts = String(token || '').split('.');
  if (parts.length !== 3) return null;

  const [header, payload, signature] = parts;
  const expected = sign(`${header}.${payload}`);
  const given = Buffer.from(signature, 'base64url');

  if (given.length !== expected.length || !crypto.timingSafeEqual(given, expected)) {
    return null;
  }

  try {
    const data = JSON.parse(Buffer.from(payload, 'base64url').toString());
    if (!data.id || !data.exp || data.exp < Math.floor(Date.now() / 1000)) {
      return null;
    }
    return data;
  } catch {
    return null;
  }
};

const publicUser = (user) => ({
  id: String(user._id),
  name: user.name,
  email: user.email,
});

const registerUser = async ({ name, email, password }) => {
  if (!name || !String(name).trim()) throw new AuthError(400, 'Nama wajib diisi');
  if (!EMAIL_REGEX.test(String(email || ''))) throw new AuthError(400, 'Format email tidak valid');
  if (!password || String(password).length < 6) throw new AuthError(400, 'Password minimal 6 karakter');

  try {
    const user = await Users.create({
      name: String(name).trim(),
      email: String(email).trim().toLowerCase(),
      passwordHash: await hashPassword(String(password)),
    });
    return { token: signToken(user._id), user: publicUser(user) };
  } catch (error) {
    if (error.code === 11000) throw new AuthError(409, 'Email sudah terdaftar');
    throw error;
  }
};

const loginUser = async ({ email, password }) => {
  const user = await Users.findOne({
    email: String(email || '').trim().toLowerCase(),
  });

  if (!user || !(await checkPassword(String(password || ''), user.passwordHash))) {
    throw new AuthError(401, 'Email atau password salah');
  }

  return { token: signToken(user._id), user: publicUser(user) };
};

const getUserById = async (id) => {
  const user = await Users.findById(id);
  return user ? publicUser(user) : null;
};

export { AuthError, signToken, verifyToken, registerUser, loginUser, getUserById };