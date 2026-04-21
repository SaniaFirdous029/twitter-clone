import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/api_service.dart';
import 'post_detail_screen.dart';

class FeedScreen extends StatefulWidget {
  @override
  _FeedScreenState createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late Future<List<Post>> futurePosts;

  @override
  void initState() {
    super.initState();
    futurePosts = ApiService.fetchPosts();
  }

  void retry() {
    setState(() {
      futurePosts = ApiService.fetchPosts();
    });
  }

  Future<void> refresh() async {
    retry();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Home"),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 600),
          child: FutureBuilder<List<Post>>(
            future: futurePosts,
            builder: (context, snapshot) {

              // 🔄 Loading
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              // ❌ Error
              if (snapshot.hasError) {
                return Center(
                  child: ElevatedButton(
                    onPressed: retry,
                    child: Text("Retry"),
                  ),
                );
              }

              // 📭 Empty
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(child: Text("No posts available"));
              }

              final posts = snapshot.data!;

              return RefreshIndicator(
                onRefresh: refresh,
                child: ListView.separated(
                  itemCount: posts.length,
                  separatorBuilder: (_, __) =>
                      Divider(thickness: 0.5, color: Colors.grey.shade300),
                  itemBuilder: (context, index) {
                    final post = posts[index];

                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                PostDetailScreen(postId: post.id),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Avatar
                            CircleAvatar(
                              radius: 22,
                              backgroundImage: NetworkImage(
                                "https://i.pravatar.cc/150?img=${post.userId}",
                              ),
                            ),
                            SizedBox(width: 10),

                            // Content
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  // Username row
                                  Row(
                                    children: [
                                      Text(
                                        "User ${post.userId}",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        "@user${post.userId}",
                                        style:
                                            TextStyle(color: Colors.grey),
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        "· 2h",
                                        style:
                                            TextStyle(color: Colors.grey),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: 4),

                                  // Title
                                  Text(
                                    post.title,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),

                                  SizedBox(height: 4),

                                  // Body
                                  Text(post.body),

                                  SizedBox(height: 10),

                                  // Action buttons
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Icon(Icons.chat_bubble_outline,
                                          size: 20),
                                      Icon(Icons.repeat, size: 20),
                                      Icon(Icons.favorite_border,
                                          size: 20),
                                      Icon(Icons.share, size: 20),
                                    ],
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}