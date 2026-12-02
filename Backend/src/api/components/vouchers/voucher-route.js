import express from 'express';

import { makeSpin, filterMyVouchers, redeemVouchers } from './voucher-controller.js';
import authMiddleware from '../../middleware/auth-middleware.js';

const route = express.Router();

export default (app) => {
  app.use('/vouchers', route);

  route.use(authMiddleware);
  route.post('/spin', makeSpin);
  route.post('/use', redeemVouchers);
  route.get('/my', filterMyVouchers);
};