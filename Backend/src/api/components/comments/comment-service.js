import dbExports from '../../../models/index.js';

const { VideoPost, Comment } = dbExports;

// Get a single item
const getVideoById = async (id) => {
  return VideoPost.findOne({ videoId: id });
};

const createVideo = async (data) => {
  return VideoPost.create({
    authorName: data.authorName,
    videoId: data.videoId,
  });
};

const editVideoLikesById = async (id, add) => {
  return VideoPost.findOneAndUpdate(
    {
      videoId: id,
      ...(add ? {} : { likes: { $gt: 0 } }),
    },
    {
      $inc: {
        likes: add ? 1 : -1,
      },
    },
    {
      new: true,
      runValidators: true,
    }
  );
};

const getComments = async (postId, query = {}) => {
  const page = Math.max(1, Number(query.page) || 1);
  const limit = Math.min(50, Math.max(1, Number(query.limit) || 10));

  const videoPost = await VideoPost.findOne({ videoId: postId });
  if (!videoPost) {
    throw new Error('Video post not found');
  }

  const [comments, total] = await Promise.all([
    Comment.find({ postId: videoPost._id })
      .sort({ createdAt: -1 })
      .skip((page - 1) * limit)
      .limit(limit)
      .lean(),

    Comment.countDocuments({ postId: videoPost._id }),
  ]);

  return {
    comments,
    pagination: {
      total,
      page,
      limit,
      totalPages: Math.ceil(total / limit),
    },
  };
};

const createComment = async (data) => {
  const post = await VideoPost.findOne({ videoId: data.postId });

  if (!post) {
    throw new Error('Video post not found');
  }

  const comment = await Comment.create({
    postId: post._id,
    author: data.author,
    content: data.content,
  });

  // Increment comment count atomically
  await VideoPost.updateOne(
    { videoId: data.postId },
    { $inc: { commentCount: 1 } }
  );

  return comment;
};

const editLikeComment = async (id, add) => {
  return Comment.findOneAndUpdate(
    {
      _id: id,
      ...(add ? {} : { likes: { $gt: 0 } }),
    },
    {
      $inc: {
        likes: add ? 1 : -1,
      },
    },
    {
      new: true,
      runValidators: true,
    }
  );
};

const createReply = async (commentId, data) => {
  return Comment.findByIdAndUpdate(
    commentId,
    {
      $push: {
        replies: {
          author: data.author,
          content: data.content,
        },
      },
    },
    {
      new: true,
      runValidators: true,
    }
  );
};

const findReply = async (commentId, replyId) => {
  const comment = await Comment.findOne(
    {
      '_id': commentId,
      'replies._id': replyId,
    },
    {
      'replies.$': 1,
    }
  );

  return comment?.replies?.[0] || null;
};

const editLikeReply = async (commentId, replyId, add) => {
  return Comment.findOneAndUpdate(
    {
      _id: commentId,
      replies: {
        $elemMatch: {
          _id: replyId,
          ...(add ? {} : { likes: { $gt: 0 } }),
        },
      },
    },
    {
      $inc: {
        'replies.$.likes': add ? 1 : -1,
      },
    },
    {
      new: true,
      runValidators: true,
    }
  );
};

const findComment = async (id) => {
  return Comment.findById(id);
};

export {
  getVideoById,
  createVideo,
  getComments,
  createComment,
  findComment,
  editLikeComment,
  createReply,
  findReply,
  editLikeReply,
  editVideoLikesById,
};
