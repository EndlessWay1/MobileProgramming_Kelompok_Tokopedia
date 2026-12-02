export default (mongoose) => {
  const transactionSchema = new mongoose.Schema(
    {
      userId: {
        type: mongoose.Schema.Types.ObjectId,
        required: true,
        index: true,
        ref: 'Users',
      },
      type: {
        type: String,
        enum: ['topup', 'purchase'],
        required: true,
      },
      amount: {
        type: Number,
        required: true,
        min: 1,
      },
      status: {
        type: String,
        enum: ['success', 'pending', 'failed', 'expired', 'cancelled'],
        default: 'success',
      },
      description: {
        type: String,
        default: '',
      },
    },
    { timestamps: true },
  );

  transactionSchema.index({ userId: 1, createdAt: -1 });

  return mongoose.models.WalletTransaction
    || mongoose.model('WalletTransaction', transactionSchema);
};