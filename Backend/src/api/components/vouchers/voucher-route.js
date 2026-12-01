import express from 'express';

import { makeSpin, filterMyVouchers } from './voucher-controller.js';

const route = express.Router();

export default (app) => {
  app.use('/vouchers', route);

  
  route.post('/spin', makeSpin);
  route.get('/my', filterMyVouchers);
};