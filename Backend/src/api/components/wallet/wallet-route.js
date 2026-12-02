import express from 'express';
import authMiddleware from '../../middleware/auth-middleware.js';
import {
  getWallet,
  topUpWallet,
  payWithWallet,
  getWalletHistory,
} from './wallet-controller.js';

const route = express.Router();

export default (app) => {
  app.use('/wallet', route);

  route.use(authMiddleware);

  route.get('/', getWallet);
  route.post('/topup', topUpWallet);
  route.post('/pay', payWithWallet);
  route.get('/history', getWalletHistory);
};