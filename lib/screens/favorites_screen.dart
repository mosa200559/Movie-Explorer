import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firebase_service.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorites"),
      ),
      body: StreamBuilder(
        stream: firestore
            .collection('favorites')
            .doc(user!.uid)
            .collection('movies')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final movies = snapshot.data!.docs;

          if (movies.isEmpty) {
            return const Center(
              child: Text(
                "No Favorite Movies Yet ❤️",
                style: TextStyle(fontSize: 22),
              ),
            );
          }

          return ListView.builder(
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];

              final image =
                  "https://image.tmdb.org/t/p/w500${movie['poster_path']}";

              return Card(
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
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}