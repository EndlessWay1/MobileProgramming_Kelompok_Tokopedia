import { verifyToken } from '../components/auth/auth-service.js';

const authMiddleware = (req, res, next) => {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;

  const payload = token ? verifyToken(token) : null;

  if (!payload) {
    return res.status(401).json({
      success: false,
      message: 'Unauthorized',
    });
  }

  req.user = { id: payload.id };
  return next();
};

export default authMiddleware;