import express from 'express';

import {
  findVideo,
  makeComment,
  filterComments,
  likeVideo,
  makeReply,
  likeComment,
  likeReply,
} from './comment-controller.js';

const route = express.Router();

export default (app) => {
  app.use('/video', route);
  app.get('/:id', findVideo);
  app.patch('/:id/like', likeVideo);
  // Comments
  app.get('/:id/comments', filterComments);
  app.post('/:id/comments', makeComment);
  // Replies
  app.post('/comments/:id/replies', makeReply);
  // Comment likes
  app.patch('/comments/:id/like', likeComment);
  // Reply likes
  app.patch('/comments/:commentId/replies/:replyId/like', likeReply);
};
