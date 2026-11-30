import mongoose from 'mongoose';

import {
  getItems,
  createItem,
  updateItem,
  deleteItem,
} from './comment-service.js';

// Get item by ID
const findVideo = async (req, res) => {
  try {
    const { id } = req.params;

    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid item ID',
      });
    }

    const item = await getVideoById(id);

    if (!item) {
      return res.status(404).json({
        success: false,
        message: 'Video not found',
      });
    }

    res.status(200).json({
      success: true,
      item,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

const likeVideo = async (req, res) => {
  try {
    const { id } = req.params;
    const { add } = req.body;

    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid video ID',
      });
    }

    if (typeof add !== 'boolean') {
      return res.status(400).json({
        success: false,
        message: 'Add must be a boolean',
      });
    }

    const video = await editLikesById(id, add);

    if (!video) {
      return res.status(404).json({
        success: false,
        message: 'Video not found or like count is already zero',
      });
    }

    res.status(200).json({
      success: true,
      message: add ? 'Video liked' : 'Video unliked',
      video,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};
// Get video comments
const filterComments = async (req, res) => {
  try {
    const { id } = req.params;

    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid video ID',
      });
    }

    const result = await getComments(id, req.query);

    res.status(200).json({
      success: true,
      ...result,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};
// Create item
const makeComment = async (req, res) => {
  try {
    const { id } = req.params;
    const { author, content } = req.body;

    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid video ID',
      });
    }

    if (!author?.trim() || !content?.trim()) {
      return res.status(400).json({
        success: false,
        message: 'Author and comment content are required',
      });
    }

    const comment = await createComment({
      postId: id,
      author,
      content,
    });

    res.status(201).json({
      success: true,
      message: 'Comment created successfully',
      comment,
    });
  } catch (error) {
    res.status(error.message === 'Video post not found' ? 404 : 400).json({
      success: false,
      message: error.message,
    });
  }
};const likeComment = async (req, res) => {
  try {
    const { id } = req.params;
    const { add } = req.body;

    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid comment ID',
      });
    }

    if (typeof add !== 'boolean') {
      return res.status(400).json({
        success: false,
        message: 'Add must be a boolean',
      });
    }

    const comment = await editLikeComment(id, add);

    if (!comment) {
      return res.status(404).json({
        success: false,
        message: 'Comment not found or like count is already zero',
      });
    }

    res.status(200).json({
      success: true,
      message: add ? 'Comment liked' : 'Comment unliked',
      comment,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

// Create reply
const makeReply = async (req, res) => {
  try {
    const { id } = req.params;
    const { author, content } = req.body;

    if (!mongoose.isValidObjectId(id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid comment ID',
      });
    }

    if (!author?.trim() || !content?.trim()) {
      return res.status(400).json({
        success: false,
        message: 'Author and reply content are required',
      });
    }

    const comment = await createReply(id, {
      author,
      content,
    });

    if (!comment) {
      return res.status(404).json({
        success: false,
        message: 'Comment not found',
      });
    }

    res.status(201).json({
      success: true,
      message: 'Reply created successfully',
      comment,
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message,
    });
  }
};

// Like / unlike reply
const likeReply = async (req, res) => {
  try {
    const { commentId, replyId } = req.params;
    const { add } = req.body;

    if (
      !mongoose.isValidObjectId(commentId) ||
      !mongoose.isValidObjectId(replyId)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid comment or reply ID',
      });
    }

    if (typeof add !== 'boolean') {
      return res.status(400).json({
        success: false,
        message: 'Add must be a boolean',
      });
    }

    const comment = await editLikeReply(commentId, replyId, add);

    if (!comment) {
      return res.status(404).json({
        success: false,
        message: 'Reply not found or like count is already zero',
      });
    }

    const reply = comment.replies.id(replyId);

    res.status(200).json({
      success: true,
      message: add ? 'Reply liked' : 'Reply unliked',
      reply,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

export {
  findVideo,
  likeVideo,
  filterComments,
  makeComment,
  likeComment,
  makeReply,
  likeReply,
};