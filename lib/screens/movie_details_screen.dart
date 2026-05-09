import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class MovieDetailsScreen
    extends StatelessWidget {
  final dynamic movie;

  const MovieDetailsScreen({
    super.key,
    required this.movie,
  });

  @override
  Widget build(BuildContext context) {
    final image =
        "https://image.tmdb.org/t/p/w500${movie['poster_path']}";

    return Scaffold(
      appBar: AppBar(
        title: Text(movie['title']),
        actions: [
          IconButton(
            onPressed: () {
              Share.share(
                "${movie['title']}\n\n"
                "⭐ ${movie['vote_average']}\n\n"
                "${movie['overview']}",
              );
            },
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Image.network(image),
            Padding(
              padding:
                  const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    movie['title'],
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    "⭐ Rating: ${movie['vote_average']}",
                    style:
                        const TextStyle(
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "📅 Release Date: ${movie['release_date']}",
                    style:
                        const TextStyle(
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    movie['overview'] ??
                        "No Description",
                    style:
                        const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}