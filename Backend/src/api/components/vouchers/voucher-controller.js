import { spinVoucher, getMyVouchers, useVouchers } from './voucher-service.js';

// Spinwheel
const makeSpin = async (req, res) => {
  try {
    const userId = req.user?.id;

    if (!userId) {
      return res.status(401).json({
        success: false,
        message: 'Unauthorized',
      });
    }

    const voucher = await spinVoucher(userId);

    res.status(201).json({
      success: true,
      message: 'Berhasil mendapatkan voucher',
      voucher,
    });
  } catch (error) {
    // Batasan spin 1 hari 1x spin
    if (error.code === 11000) {
      return res.status(429).json({
        success: false,
        message: 'Maaf, Spin hanya bisa dilakukan 1x/hari!',
      });
    }

    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

// Mengambil daftar vouchers
const filterMyVouchers = async (req, res) => {
  try {
    const userId = req.user?.id;

    if (!userId) {
      return res.status(401).json({
        success: false,
        message: 'Unauthorized',
      });
    }

    const vouchers = await getMyVouchers(userId, req.query.status);

    res.status(200).json({
      success: true,
      vouchers,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

const redeemVouchers = async (req, res) => {
  try {
    const userId = req.user?.id;
    if (!userId) {
      return res.status(401).json({ success: false, message: 'Unauthorized' });
    }

    const { voucherIds } = req.body;
    if (!Array.isArray(voucherIds) || voucherIds.length === 0) {
      return res
        .status(400)
        .json({ success: false, message: 'voucherIds wajib diisi' });
    }

    await useVouchers(userId, voucherIds);
    res.status(200).json({ success: true, message: 'Voucher berhasil dipakai' });
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

export { 
  makeSpin, 
  filterMyVouchers,
  redeemVouchers
};