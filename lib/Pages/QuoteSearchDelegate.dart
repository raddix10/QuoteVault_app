import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class QuoteSearchDelegate extends SearchDelegate {
  final supabase = Supabase.instance.client;

  @override
  String get searchFieldLabel => "Search quotes or author";

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }
  @override
  ThemeData appBarTheme(BuildContext context) {
    return ThemeData(
      scaffoldBackgroundColor: const Color(0xFF0B1220),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0B1220),
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.white54),
        border: InputBorder.none,
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(color: Colors.white),
      ),
    );
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.trim().isEmpty) {
      return const Center(
        child: Text(
          "Search quotes by keyword or author",
          style: TextStyle(color: Colors.white60),
        ),
      );
    }
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _searchQuotes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              "No results found",
              style: TextStyle(color: Colors.white60),
            ),
          );
        }

        final results = snapshot.data!;

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            final quote = results[index];
            return _quoteItem(quote);
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _searchQuotes() async {
    final response = await supabase
        .from('quotes')
        .select('id, text, author')
        .or(
      'text.ilike.%$query%,author.ilike.%$query%',
    )
        .limit(30);

    return List<Map<String, dynamic>>.from(response);
  }

  Widget _quoteItem(Map<String, dynamic> quote) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "\"${quote['text']}\"",
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            "— ${quote['author']}",
            style: const TextStyle(color: Colors.white60),
          ),
        ],
      ),
    );
  }
}
