import express from 'express';

import { register, login, me } from './auth-controller.js';
import authMiddleware from '../../middleware/auth-middleware.js';

const route = express.Router();

export default (app) => {
  app.use('/auth', route);

  route.post('/register', register);
  route.post('/login', login);
  route.get('/me', authMiddleware, me);
};