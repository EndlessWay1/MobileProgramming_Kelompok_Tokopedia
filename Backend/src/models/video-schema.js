export default (db) => {
  const VideoPostSchema = new db.Schema(
    {
      authorName: {
        type: String,
        required: true,
      },
      videoId: {
        type: String,
        required: true,
        unique: true,
        trim: true,
      },
      likes: {
        type: Number,
        default: 0,
        min: 0,
      },
      commentCount: {
        type: Number,
        default: 0,
        min: 0,
      },
      views: {
        type: Number,
        default: 0,
        min: 0,
      },
    },
    {
      timestamps: true,
    }
  );

  return db.models.VideoPost || db.model('VideoPost', VideoPostSchema);
};
