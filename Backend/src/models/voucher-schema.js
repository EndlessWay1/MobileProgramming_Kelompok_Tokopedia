export default (db) => {
  const VoucherSchema = new db.Schema(
    {
      userId: { type: String, required: true, index: true },
      code: { type: String, required: true, unique: true },
      discountPercent: { type: Number, required: true, min: 1, max: 100 },
      category: {
        type: String,
        required: true,
        enum: [
          'footwear',
          'bags',
          'electronics',
          'accessories',
          'clothing',
          'cosmetics',
          'health',
          'toys',
        ],
      },
      status: { type: String, enum: ['unused', 'used'], default: 'unused' },
      spinDay: { type: String, required: true },
      obtainedAt: { type: Date, default: Date.now },
      expiresAt: { type: Date, required: true },
      usedAt: { type: Date, default: null },
      orderId: { type: String, default: null },
    },
    { timestamps: true }
  );

  // Spin 1 hari 1x
  VoucherSchema.index({ userId: 1, spinDay: 1 }, { unique: true });

  return db.models.Vouchers || db.model('Vouchers', VoucherSchema);
};