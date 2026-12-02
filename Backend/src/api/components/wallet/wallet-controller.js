import dbExports from '../../../models/index.js';

const { Wallet, WalletTransaction } = dbExports;

const parseAmount = (value) => {
  const amount = Number(value);
  return Number.isSafeInteger(amount) && amount > 0 ? amount : null;
};

export const getWallet = async (req, res) => {
  const userId = req.user.id;

  try {
    const wallet = await Wallet.findOneAndUpdate(
      { userId },
      { $setOnInsert: { userId, balance: 0 } },
      { new: true, upsert: true, setDefaultsOnInsert: true },
    );

    return res.json({
      success: true,
      data: { balance: wallet.balance },
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil saldo.',
    });
  }
};

export const topUpWallet = async (req, res) => {
  const userId = req.user.id;
  const amount = parseAmount(req.body.amount);

  if (amount === null) {
    return res.status(400).json({
      success: false,
      message: 'Nominal top up harus berupa angka lebih dari 0.',
    });
  }

  try {
    const wallet = await Wallet.findOneAndUpdate(
      { userId },
      {
        $inc: { balance: amount },
        $setOnInsert: { userId },
      },
      {
        new: true,
        upsert: true,
        setDefaultsOnInsert: true,
      },
    );

    await WalletTransaction.create({
      userId,
      type: 'topup',
      amount,
      status: 'success',
      description: 'Top up saldo',
    });

    return res.json({
      success: true,
      message: 'Top up berhasil.',
      data: { balance: wallet.balance },
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Top up gagal.',
    });
  }
};

export const payWithWallet = async (req, res) => {
  const userId = req.user.id;
  const amount = parseAmount(req.body.amount);
  const description = typeof req.body.description === 'string'
    ? req.body.description.trim().slice(0, 200)
    : '';

  if (amount === null) {
    return res.status(400).json({
      success: false,
      message: 'Nominal pembayaran tidak valid.',
    });
  }

  try {
    const wallet = await Wallet.findOneAndUpdate(
      { userId, balance: { $gte: amount } },
      { $inc: { balance: -amount } },
      { new: true },
    );

    if (!wallet) {
      return res.status(400).json({
        success: false,
        message: 'Saldo tidak cukup.',
      });
    }

    try {
      await WalletTransaction.create({
        userId,
        type: 'purchase',
        amount,
        status: 'success',
        description: description || 'Pembelian',
      });
    } catch (txError) {
      await Wallet.updateOne({ userId }, { $inc: { balance: amount } });
      throw txError;
    }

    return res.json({
      success: true,
      message: 'Pembayaran berhasil.',
      data: { balance: wallet.balance },
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Pembayaran gagal.',
    });
  }
};

export const getWalletHistory = async (req, res) => {
  const userId = req.user.id;

  try {
    const transactions = await WalletTransaction.find({ userId })
      .sort({ createdAt: -1 })
      .lean();

    return res.json({
      success: true,
      data: transactions,
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil riwayat.',
    });
  }
};