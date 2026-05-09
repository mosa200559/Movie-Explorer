import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firebase_service.dart';

import 'movie_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController =
      TextEditingController();

  List movies = [];

  Set<int> favoriteIds = {};

  final String apiKey =
      "726638937fb2710b8f156a308b168771";

  @override
  void initState() {
    super.initState();

    loadFavorites();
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

  Future<void> searchMovies(String movieName) async {
    final url =
        "https://api.themoviedb.org/3/search/movie?api_key=$apiKey&query=$movieName";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        movies = data['results'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Search"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              onSubmitted: (value) {
                searchMovies(value);
              },
              decoration: InputDecoration(
                hintText: "Search Movies...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(15),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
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
                  child: Card(
                    margin: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Image.network(
                          image,
                          height: 150,
                          width: 100,
                          fit: BoxFit.cover,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Padding(
                            padding:
                                const EdgeInsets.all(8.0),
                            child: Text(
                              movie['title'],
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () async {
                            final user =
                                FirebaseAuth
                                    .instance
                                    .currentUser;

                            if (user == null) return;

                            final int movieId =
                                movie['id'];

                            final docRef = firestore
                                .collection(
                                    'favorites')
                                .doc(user.uid)
                                .collection(
                                    'movies')
                                .doc(movieId
                                    .toString());

                            setState(() {
                              if (favoriteIds
                                  .contains(
                                      movieId)) {
                                favoriteIds.remove(
                                    movieId);
                              } else {
                                favoriteIds.add(
                                    movieId);
                              }
                            });

                            if (favoriteIds
                                .contains(movieId)) {
                              await docRef.set({
                                'id': movie['id'],
                                'title':
                                    movie['title'],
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