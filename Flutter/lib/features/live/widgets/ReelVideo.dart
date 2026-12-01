import 'dart:math';

import 'package:aplikasi_tokped/features/live/widgets/CommentSheets.dart';
import 'package:aplikasi_tokped/features/live/widgets/ReelBag.dart';
import 'package:aplikasi_tokped/features/live/widgets/ReelSkeleton.dart';
import 'package:aplikasi_tokped/features/product/presentation/pages/product_detail_page.dart';
import 'package:aplikasi_tokped/features/profile/data/secure_storage.dart';
import 'package:aplikasi_tokped/features/profile/presentation/pages/register_page.dart';
import 'package:aplikasi_tokped/models/shopping_item.dart';
import 'package:aplikasi_tokped/utils.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:aplikasi_tokped/config.dart';
import 'package:flutter/services.dart';

class ReelStats {
  final int likes, comments;
  const ReelStats({required this.likes, required this.comments});
}

class ReelVideo extends StatefulWidget {
  final ShoppingItem item;

  final bool isActive;

  // fetching from the db
  // final Stream<ReelStats> statsStream;

  const ReelVideo({super.key, this.isActive = true, required this.item});

  @override
  State<ReelVideo> createState() => _ReelVideoState();
}

class _ReelVideoState extends State<ReelVideo> {
  late Future<ReelStats> _stats;
  VideoPlayerController? c; // controller for video

  bool isInitializing = true;
  String? errorMessage;

  bool play = true;
  int shares = 0;
  bool liked = false;
  bool likedFinish = true;
  bool shared = false;

  double rotation = 0;

  String? id;

  @override
  void initState() {
    super.initState();
    rotation = Random().nextDouble();

    id = extractGoogleDriveId(widget.item.video);
    if (id == null) {
      isInitializing = false;
      errorMessage = 'Invalid video URL';
      debugPrint(widget.item.video);

      return;
    }
    initializeVideo(id!);
    _stats = fetchVideoStats(id!);
  }

  static String formatNumberCount(int num) {
    // one mill club
    String val = num.toString();
    if (num >= 1_000_000) {
      val = '${val.substring(0, val.length - 3)}M';
    } else if (num >= 1_000) {
      val = '${val.substring(0, val.length - 3)}K';
    }
    return val;
  }

  static String? extractGoogleDriveId(String url) {
    final regex = RegExp(r'[?&]id=([^&]+)');
    final match = regex.firstMatch(url);

    return match?.group(1);
  }

  Future<void> initializeVideo(String id) async {
    final controller = VideoPlayerController.networkUrl(
      Uri.parse('${AppConfig.baseUrl}/api/videos/$id'),
    );

    c = controller;
    controller.addListener(videoListener);

    try {
      await controller.initialize();

      if (!mounted) return;

      setState(() {
        isInitializing = false;
      });

      if (widget.isActive) await controller.play();
    } catch (e) {
      debugPrint('VIDEO INITIALIZATION FAILED: $e');

      if (!mounted) return;

      setState(() {
        isInitializing = false;
        errorMessage = e.toString();
      });
    }
  }

  void videoListener() {
    if (!mounted || c == null) return;

    final error = c!.value.errorDescription;

    if (c!.value.hasError && error != errorMessage) {
      debugPrint('VIDEO ERROR: $error');

      setState(() {
        errorMessage = error;
      });
    }
  }

  @override
  void dispose() {
    c?.removeListener(videoListener);
    c?.dispose();

    super.dispose();
  }

  void retry() {
    c?.removeListener(videoListener);
    c?.dispose();
    debugPrint('RETRY');

    c = null;

    final id = extractGoogleDriveId(widget.item.video);
    if (id == null) {
      setState(() => errorMessage = 'Invalid video URL');
      debugPrint(widget.item.video);
      return;
    }

    setState(() {
      isInitializing = true;
      errorMessage = null;
    });
    initializeVideo(id);
  }

  @override
  void didUpdateWidget(covariant ReelVideo old) {
    super.didUpdateWidget(old);

    if (c == null || !c!.value.isInitialized) {
      return;
    }

    if (widget.isActive && !old.isActive) {
      play = true;
      c!.play();
    } else if (!widget.isActive && old.isActive) {
      c!.pause();
    }
  }

  Future<void> showCommentsSheet(
    BuildContext context, {
    required String reelId,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true, // lets the sheet go taller than half the screen
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return CommentsSheet(
            reelId: reelId,
            scrollController: scrollController,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (errorMessage != null) {
      return Center(
        child: Column(
          children: [
            Text(
              "An Error has occured: $errorMessage",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF05150E)),
            ),
            SizedBox(height: 10),
            IconButton(
              onPressed: retry,
              icon: Icon(Icons.refresh),
              style: IconButton.styleFrom(
                backgroundColor: Color(0xFF28a976),
                hoverColor: Color(0xFF56d7a3),
              ),
            ),
          ],
        ),
      );
    }
    // wait for video controller to be init
    if (isInitializing || c == null || !c!.value.isInitialized) {
      return const ReelSkeleton();
    }

    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: c!,
      builder: (context, value, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(
              onTap: () {
                setState(() => play = !play);
                play ? c!.play() : c!.pause();
              },
              child: SizedBox(
                width: double.infinity,
                height: 660,
                child: VideoPlayer(c!),
              ),
            ),

            if (value.isBuffering) const CircularProgressIndicator(),

            if (!play)
              CircleAvatar(
                backgroundColor: Colors.white24,
                radius: 35,
                child: Icon(Icons.play_arrow, size: 35),
              ),

            Positioned(
              top: 430,
              right: 15,
              child: FutureBuilder(
                future: _stats,
                builder: (context, asyncSnapshot) {
                  if (asyncSnapshot.hasError) {
                    return Center(child: const Text('Unable to load stats'));
                  } else if (asyncSnapshot.hasData) {
                    final stats = asyncSnapshot.data!;
                    return Column(
                      mainAxisSize: MainAxisSize.min,

                      children: [
                        // LIKES
                        IconButton(
                          onPressed: likedFinish
                              ? () async {
                                  final user =
                                      await ProfileStorage.getProfile();
                                  final username =
                                      user['username']?.trim() ?? '';

                                  final newLikedState = !liked;
                                  if (username.isEmpty) {
                                    if (!context.mounted) return;
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => RegisterPage(
                                          onRegisterSuccess: () {
                                            Navigator.pop(context);
                                          },
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  setState(() {
                                    likedFinish = false;
                                    liked = newLikedState;
                                  });

                                  try {
                                    await likeVideo(id!, newLikedState);
                                  } catch (e) {
                                    if (!mounted) return;
                                    setState(() {
                                      liked = !newLikedState;
                                    });
                                  } finally {
                                    setState(() {
                                      likedFinish = true;
                                    });
                                  }
                                }
                              : null,
                          icon: Icon(
                            !liked ? Icons.favorite_border : Icons.favorite,
                            size: 28,
                            color: Colors.white,
                          ),
                        ),

                        SizedBox(height: 5),
                        Text(
                          formatNumberCount(stats.likes + (liked ? 1 : 0)),
                          style: TextStyle(fontSize: 12, color: Colors.white),
                        ),
                        SizedBox(height: 16),

                        // COMMENT
                        IconButton(
                          onPressed: () =>
                              showCommentsSheet(context, reelId: id!),
                          icon: Icon(
                            Icons.comment,
                            size: 28,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          formatNumberCount(stats.comments),
                          style: TextStyle(fontSize: 12, color: Colors.white),
                        ),
                        SizedBox(height: 16),

                        // SHARE/SEND
                        IconButton(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: widget.item.video),
                            );

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Video Download Link Copied to clipboard',
                                  ),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                          icon: Icon(Icons.send, size: 28, color: Colors.white),
                        ),
                        SizedBox(height: 5),
                      ],
                    );
                  } else {
                    return CircularProgressIndicator();
                  }
                },
              ),
            ),

            Positioned(
              top: 580,
              left: 30,
              child: Transform.rotate(
                angle: rotation,
                child: ReelBag(
                  thumbnail: widget.item.thumbnail,
                  onTap: () async {
                    c?.pause();
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailPage(
                          product: toMock(widget.item),
                          shoppingItem: widget.item,
                        ),
                      ),
                    );
                    if (mounted && play && widget.isActive) c?.play();
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
