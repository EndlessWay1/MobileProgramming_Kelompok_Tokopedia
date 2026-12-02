export default (mongoose) => {
  const walletSchema = new mongoose.Schema(
    {
      userId: {
        type: mongoose.Schema.Types.ObjectId,
        required: true,
        unique: true,
        ref: 'Users',
      },
      balance: {
        type: Number,
        default: 0,
        min: 0,
      },
    },
    { timestamps: true },
  );

  return mongoose.models.Wallet
    || mongoose.model('Wallet', walletSchema);
};