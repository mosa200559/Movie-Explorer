import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firebase_service.dart';

import 'movie_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List movies = [];

  Set<int> favoriteIds = {};

  final String apiKey =
      "726638937fb2710b8f156a308b168771";

  @override
  void initState() {
    super.initState();

    getTrendingMovies();
    loadFavorites();
  }

  Future<void> getTrendingMovies() async {
    final url =
        "https://api.themoviedb.org/3/trending/movie/week?api_key=$apiKey";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        movies = data['results'];
      });
    }
  }

  Future<void> loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final snapshot = await firestore
        .collection('favorites')
        .doc(user.uid)
        .collection('movies')
        .get();

    favoriteIds.clear();

    for (var doc in snapshot.docs) {
      favoriteIds.add(doc['id']);
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.movie,
              color: Colors.red,
              size: 30,
            ),
            SizedBox(width: 10),
            Text(
              "Movie Explorer",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: movies.isEmpty
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(12),
                  height: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    image: DecorationImage(
                      image: NetworkImage(
                        "https://image.tmdb.org/t/p/w500${movies[0]['poster_path']}",
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.9),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      mainAxisAlignment:
                          MainAxisAlignment.end,
                      children: [
                        Text(
                          movies[0]['title'],
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          movies[0]['overview'] ?? "",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.62,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: movies.length,
                    itemBuilder: (context, index) {
                      final movie = movies[index];

                      final image =
                          "https://image.tmdb.org/t/p/w500${movie['poster_path']}";

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  MovieDetailsScreen(
                                movie: movie,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade900,
                            borderRadius:
                                BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius:
                                          const BorderRadius.vertical(
                                        top: Radius.circular(20),
                                      ),
                                      child: Image.network(
                                        image,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Positioned(
                                      top: 10,
                                      right: 10,
                                      child: Container(
                                        padding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          borderRadius:
                                              BorderRadius.circular(
                                                  10),
                                        ),
                                        child: Text(
                                          "⭐ ${movie['vote_average'].toStringAsFixed(1)}",
                                          style:
                                              const TextStyle(
                                            color: Colors.white,
                                            fontWeight:
                                                FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 10,
                                      left: 10,
                                      child: IconButton(
                                        onPressed: () async {
                                          final user =
                                              FirebaseAuth
                                                  .instance
                                                  .currentUser;

                                          if (user == null)
                                            return;

                                          final int movieId =
                                              movie['id'];

                                          final docRef =
                                              firestore
                                                  .collection(
                                                      'favorites')
                                                  .doc(
                                                      user.uid)
                                                  .collection(
                                                      'movies')
                                                  .doc(movieId
                                                      .toString());

                                          setState(() {
                                            if (favoriteIds
                                                .contains(
                                                    movieId)) {
                                              favoriteIds
                                                  .remove(
                                                      movieId);
                                            } else {
                                              favoriteIds.add(
                                                  movieId);
                                            }
                                          });

                                          if (favoriteIds
                                              .contains(
                                                  movieId)) {
                                            await docRef.set({
                                              'id':
                                                  movie['id'],
                                              'title': movie[
                                                  'title'],
                                              'poster_path':
                                                  movie[
                                                      'poster_path'],
                                              'vote_average':
                                                  movie[
                                                      'vote_average'],
                                            });
                                          } else {
                                            await docRef.delete();
                                          }
                                        },
                                        icon: Icon(
                                          favoriteIds.contains(
                                                  movie['id'])
                                              ? Icons.favorite
                                              : Icons
                                                  .favorite_border,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.all(10),
                                child: Text(
                                  movie['title'],
                                  maxLines: 2,
                                  overflow:
                                      TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}