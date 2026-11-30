import VideoPostModel from '../../../models/video-schema.js';
import CommentModel from '../../../models/comment-schema.js';
import ItemsModel from '../../../models/items-schema.js';

// Fake authors (no User model required)
const authors = [
  'Alex Morgan',
  'John Smith',
  'Sarah Wilson',
  'David Anderson',
  'Emily Johnson',
  'Michael Brown',
  'Sophia Martinez',
  'Daniel Taylor',
  'Olivia Thomas',
  'James White',
];

// Comment content
const commentContents = [
  'This looks amazing!',
  'Where did you get this?',
  'Definitely adding this to my wishlist.',
  'Great quality!',
  'I really like this product.',
  'Is this worth buying?',
  'Been looking for something like this!',
  'The design looks awesome.',
  'Can you make a review about this?',
  'Love this!',
  'This is exactly what I need.',
  'Highly recommended!',
  'Does it come in other colors?',
  'Looks interesting!',
  'Nice product!',
];

// Reply content
const replyContents = [
  'Thank you!',
  'I agree with you!',
  'Absolutely!',
  'You should definitely try it.',
  'I was thinking the same thing.',
  'Thanks for your feedback!',
  'Yes, it really is!',
  'Good question!',
  'I think so too.',
  'Glad you like it!',
];

// Random number helper
const randomInt = (min, max) =>
  Math.floor(Math.random() * (max - min + 1)) + min;

// Random array selection
const randomItem = (array) => array[Math.floor(Math.random() * array.length)];

const getVideoId = (url) => {
  try {
    const parsedUrl = new URL(url);

    return (
      parsedUrl.searchParams.get('id') ||
      parsedUrl.pathname.split('/').filter(Boolean).pop() ||
      url
    );
  } catch {
    return url;
  }
};

// Generate a random comment
const generateComment = (postId) => {
  const replyCount = randomInt(0, 3);

  const replies = Array.from({ length: replyCount }, () => ({
    author: randomItem(authors),
    content: randomItem(replyContents),
    likes: randomInt(0, 30),
  }));

  return {
    postId,
    author: randomItem(authors),
    content: randomItem(commentContents),
    likes: randomInt(0, 150),
    replies,
  };
};

// Seed video posts and comments
const seedVideoPosts = async (db) => {
  const Items = db.models.Items || ItemsModel(db);
  const VideoPost = db.models.VideoPost || VideoPostModel(db);
  const Comment = db.models.Comment || CommentModel(db);
  const items = await Items.find({
    video: {
      $exists: true,
      $nin: [null, ''],
    },
  });

  let insertedPosts = 0;
  let existingPosts = 0;
  let insertedComments = 0;

  for (const item of items) {
    const videoId = getVideoId(item.video);

    if (!videoId) continue;

    let post = await VideoPost.findOne({ videoId });

    if (!post) {
      post = await VideoPost.create({
        authorName: randomItem(authors),
        videoId, // Store the extracted ID, not the entire URL
        likes: randomInt(10, 1500),
        commentCount: 0,
        views: randomInt(100, 15000),
      });

      insertedPosts++;
    } else {
      existingPosts++;
    }

    // Preserve existing comments when seeding again
    const currentCommentCount = await Comment.countDocuments({
      postId: post._id,
    });

    if (currentCommentCount === 0) {
      const commentCount = randomInt(3, 10);

      const comments = Array.from({ length: commentCount }, () =>
        generateComment(post._id)
      );

      await Comment.insertMany(comments);

      insertedComments += commentCount;

      await VideoPost.updateOne({ _id: post._id }, { $set: { commentCount } });
    } else {
      await VideoPost.updateOne(
        { _id: post._id },
        { $set: { commentCount: currentCommentCount } }
      );
    }
  }
  console.log('Video posts seeding completed:', {
    totalItemsWithVideo: items.length,
    insertedPosts,
    existingPosts,
    insertedComments,
  });

  return {
    insertedPosts,
    existingPosts,
    insertedComments,
  };
};

export { seedVideoPosts };
