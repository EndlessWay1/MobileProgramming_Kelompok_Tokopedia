export default (db) => {
  const ReplySchema = new db.Schema(
    {
      author: {
        type: String,
        required: true,
      },
      content: {
        type: String,
        required: true,
        trim: true,
      },
      likes: {
        type: Number,
        default: 0,
        min: 0,
      },
    },
    {
      timestamps: true,
    }
  );

  const CommentSchema = new db.Schema(
    {
      postId: {
        type: db.Schema.Types.ObjectId,
        ref: 'VideoPost',
        required: true,
        index: true,
      },
      author: {
        type: String,
        required: true,
      },
      content: {
        type: String,
        required: true,
        trim: true,
      },
      likes: {
        type: Number,
        default: 0,
        min: 0,
      },
      replies: {
        type: [ReplySchema],
        default: [],
      },
    },
    {
      timestamps: true,
    }
  );

  return db.models.Comment || db.model('Comment', CommentSchema);
};
