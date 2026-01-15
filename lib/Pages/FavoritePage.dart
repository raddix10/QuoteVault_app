import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> _fetchFavorites() async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final response = await supabase
        .from('user_favorites')
        .select('''
          quote_id,
          quotes (
            id,
            text,
            author
          )
        ''')
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return response
        .where((row) => row['quotes'] != null)
        .map<Map<String, dynamic>>((row) {
      final quote = row['quotes'] as Map<String, dynamic>;
      quote['id'] = row['quote_id'];
      return quote;
    }).toList();
  }

  /// Remove favorite
  Future<void> _removeFavorite(String quoteId) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    await supabase
        .from('user_favorites')
        .delete()
        .eq('user_id', user.id)
        .eq('quote_id', quoteId);

    setState(() {}); // refresh favorites list
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1220),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context, true),
        ),
        title: const Text(
          "Favorites",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const SizedBox(height: 28),

          const Text(
            "All Favorites",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          FutureBuilder<List<Map<String, dynamic>>>(
            future: _fetchFavorites(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.only(top: 32),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF3B82F6),
                    ),
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(top: 32),
                  child: Center(
                    child: Text(
                      "No favorites yet ❤️",
                      style: TextStyle(color: Colors.white60),
                    ),
                  ),
                );
              }

              final favorites = snapshot.data!;

              return Column(
                children: favorites.map((quote) {
                  return _favoriteQuoteCard(
                    quote: quote['text'],
                    author: quote['author'],
                    onRemove: () => _removeFavorite(quote['id']),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Favorite Quote Card
  Widget _favoriteQuoteCard({
    required String quote,
    required String author,
    required VoidCallback onRemove,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Favorite toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "FAVORITE",
                style: TextStyle(
                  color: Color(0xFF3B82F6),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.favorite, color: Colors.redAccent),
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "\"$quote\"",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "— $author",
            style: const TextStyle(color: Colors.white60),
          ),
        ],
      ),
    );
  }
}
