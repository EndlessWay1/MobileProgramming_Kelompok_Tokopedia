import 'dart:async';
import 'dart:convert';

import 'package:aplikasi_tokped/features/live/widgets/ReelVideo.dart';
import 'package:aplikasi_tokped/features/product/presentation/pages/product_detail_page.dart';
import 'package:aplikasi_tokped/features/live/data/comments.dart';
import 'package:flutter/foundation.dart';

import 'package:aplikasi_tokped/models/shopping_item.dart';
import 'package:http/http.dart' as http;
import 'package:aplikasi_tokped/config.dart';


Future<List<ShoppingItem>> fetchShoppingItem() async {
  final client = http.Client();
  final List<ShoppingItem> allItems = [];
  int page = 1;
  bool hasNextPage = true;

  try {
    while (hasNextPage) {
      final response = await client.get(
        Uri.parse('${AppConfig.baseUrl}/api/items?page=$page&limit=100'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to load items: ${response.statusCode}');
      }

      final parsed = jsonDecode(response.body) as Map<String, dynamic>;
      final items = await compute(parseShoppingItem, response.body);
      allItems.addAll(items);

      hasNextPage = parsed['pagination']?['hasNextPage'] == true;
      page++;
    }

    return allItems;
  } finally {
    client.close();
  }
}

Future<List<Comments>> fetchComments(String id) async {
  final res = await http.Client().get(
    Uri.parse('${AppConfig.baseUrl}/api/videos/$id/comments'),
  );

  return compute((String resBody) {
    final parsed = jsonDecode(resBody) as Map<String, dynamic>;
    debugPrint(
      "============================================DATA COMMENTS========================================",
    );
    debugPrint(parsed.toString());
    return parsed['comments']
        .map<Comments>((json) => Comments.fromJson(json))
        .toList();
    ;
  }, res.body);
}

Future<ReelStats> fetchVideoStats(String videoId) async {
  debugPrint("VIDEO ID: $videoId");
  final client = http.Client();

  try {
    final response = await client.get(
      Uri.parse('${AppConfig.baseUrl}/api/videos/$videoId/info'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      debugPrint(
        "============================================DATA========================================",
      );
      debugPrint(data.toString());

      final result = data['item'];
      return ReelStats(
        likes: (result['likes'] as num?)?.toInt() ?? 0,
        comments: (result['commentCount'] as num?)?.toInt() ?? 0,
      );
    }

    throw Exception('Failed to fetch video stats: ${response.body}');
  } finally {
    client.close();
  }
}

List<ShoppingItem> parseShoppingItem(String responseBody) {
  final parsed = jsonDecode(responseBody) as Map<String, dynamic>;
  return parsed['items']
      .map<ShoppingItem>((json) => ShoppingItem.fromJson(json))
      .toList();
}

Future<void> makeComments(String reelId, String author, String content) async {
  final client = http.Client();

  try {
    final res = await client.post(
      Uri.parse('${AppConfig.baseUrl}/api/videos/$reelId/comments'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'postId': reelId,
        'author': author,
        'content': content,
      }),
    );

    if (res.statusCode == 201 || res.statusCode == 200) {
      print('Comment created successfully');
    }
    // } catch (e) {
    //   print('Error creating comment: $e');
  } finally {
    client.close();
  }
}

Future<void> makeReply(String commentId, String author, String content) async {
  final client = http.Client();

  try {
    final res = await client.post(
      Uri.parse('${AppConfig.baseUrl}/api/videos/comments/$commentId/replies'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'author': author, 'content': content}),
    );

    if (res.statusCode == 201 || res.statusCode == 200) {
      print('Reply created successfully');
    }
    // } catch (e) {
    //   print('Error creating comment: $e');
  } finally {
    client.close();
  }
}

Future<void> likeVideo(String videoId, bool liked) async {
  final client = http.Client();

  try {
    final res = await client.patch(
      Uri.parse('${AppConfig.baseUrl}/api/videos/$videoId/like'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'add': liked}),
    );

    if (res.statusCode == 201 || res.statusCode == 200) {
      print('Reply created successfully');
    }
    // } catch (e) {
    //   print('Error creating comment: $e');
  } finally {
    client.close();
  }
}

Future<void> likeComment(String commentId, bool liked) async {
  final client = http.Client();

  try {
    final res = await client.patch(
      Uri.parse('${AppConfig.baseUrl}/api/videos/comments/$commentId/like'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'add': liked}),
    );

    if (res.statusCode == 201 || res.statusCode == 200) {
      print('Reply created successfully');
    }
    // } catch (e) {
    //   print('Error creating comment: $e');
  } finally {
    client.close();
  }
}

Future<void> likeReply(String commentId, String replyId, bool liked) async {
  final client = http.Client();

  try {
    final res = await client.patch(
      Uri.parse(
        '${AppConfig.baseUrl}/api/videos/comments/$commentId/replies/$replyId/like',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'add': liked}),
    );

    if (res.statusCode == 201 || res.statusCode == 200) {
      print('Reply created successfully');
    }
    // } catch (e) {
    //   print('Error creating comment: $e');
  } finally {
    client.close();
  }
}

MockProductItem toMock(ShoppingItem s) => MockProductItem(
  title: s.title, // adjust the field names
  description: s.description, // to match your ShoppingItem
  price: s.price,
  discountPercentage: s.discountPercentage,
  rating: s.rating,
  stock: s.stock,
  brand: s.brand,
  category: s.category,
  sku: s.sku,
  thumbnail: s.thumbnail,
  images: s.images,
);
