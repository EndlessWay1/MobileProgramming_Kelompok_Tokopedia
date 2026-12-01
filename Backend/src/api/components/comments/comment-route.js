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
  app.use('/videos', route);
  route.get('/:id/info', findVideo);
  route.patch('/:id/like', likeVideo);
  // Comments
  route.get('/:id/comments', filterComments);
  route.post('/:id/comments', makeComment);
  // Replies
  route.post('/comments/:id/replies', makeReply);
  // Comment likes
  route.patch('/comments/:id/like', likeComment);
  // Reply likes
  route.patch('/comments/:commentId/replies/:replyId/like', likeReply);
};
