import 'package:flutter/material.dart';
import 'package:quotevault_app/Pages/QuoteSearchDelegate.dart';
import 'package:quotevault_app/Pages/ShareQuoteCardPage.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> quotes = [];
  Map<String, dynamic>? quoteOfDay;

  bool isLoadingMore = false;
  bool isInitialLoading = true;

  int page = 0;
  final int pageSize = 10;

  @override
  void initState() {
    super.initState();
    _fetchQuoteOfDay();
    _fetchQuotes();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !isLoadingMore) {
        _fetchQuotes();
      }
    });
  }

  /// Fetch Quote of the Day
  Future<void> _fetchQuoteOfDay() async {
    try {
      final data = await supabase
          .from('quotes')
          .select('id, text, author')
          .eq('is_featured', true)
          .limit(1)
          .maybeSingle();

      setState(() {
        quoteOfDay = data;
      });
    } catch (e) {
      debugPrint("Quote of day error: $e");
    }
  }

  /// Fetch user's favorite quote IDs
  Future<Set<String>> _fetchFavoriteQuoteIds() async {
    final user = supabase.auth.currentUser;
    if (user == null) return {};

    final response = await supabase
        .from('user_favorites')
        .select('quote_id')
        .eq('user_id', user.id);

    return response
        .map<String>((row) => row['quote_id'] as String)
        .toSet();
  }

  /// Fetch paginated quotes (WITH favorite sync)
  Future<void> _fetchQuotes() async {
    setState(() => isLoadingMore = true);

    try {
      final from = page * pageSize;
      final to = from + pageSize - 1;

      // 1️⃣ Fetch favorite IDs
      final favoriteIds = await _fetchFavoriteQuoteIds();

      // 2️⃣ Fetch quotes
      final response = await supabase
          .from('quotes')
          .select('id, text, author')
          .order('created_at', ascending: false)
          .range(from, to);

      if (response.isNotEmpty) {
        setState(() {
          quotes.addAll(
            response.map<Map<String, dynamic>>((q) {
              return {
                ...q,
                'isFav': favoriteIds.contains(q['id']),
              };
            }).toList(),
          );
          page++;
        });
      }
    } catch (e) {
      debugPrint("Pagination error: $e");
    } finally {
      setState(() {
        isLoadingMore = false;
        isInitialLoading = false;
      });
    }
  }

  /// Toggle favorite
  Future<void> _toggleFavorite(Map<String, dynamic> quote) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final isFav = quote['isFav'];

    setState(() {
      quote['isFav'] = !isFav; // optimistic UI
    });

    try {
      if (!isFav) {
        await supabase.from('user_favorites').insert({
          'user_id': user.id,
          'quote_id': quote['id'],
        });
      } else {
        await supabase
            .from('user_favorites')
            .delete()
            .eq('user_id', user.id)
            .eq('quote_id', quote['id']);
      }
    } catch (e) {
      // rollback on error
      setState(() {
        quote['isFav'] = isFav;
      });
    }
  }

  Future<void> _reloadHome() async {
    setState(() {
      quotes.clear();
      page = 0;
      isInitialLoading = true;
    });

    await _fetchQuotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1220),
        elevation: 0,
        title: const Text(
          "QuoteVault",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              showSearch(
                context: context,
                delegate: QuoteSearchDelegate(),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.redAccent),
            onPressed: () {
              Navigator.pushNamed(context, '/fav').then((result) {
                if (result == true) {
                  _reloadHome();
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),
      body: isInitialLoading
          ? const Center(
        child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
      )
          : ListView(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const SizedBox(height: 16),

          /// Quote of the Day
          const Text(
            "QUOTE OF THE DAY",
            style: TextStyle(
              color: Colors.white54,
              fontSize: 12,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          _quoteOfDayCard(),

          const SizedBox(height: 28),

          /// Recent Inspiration Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Recent Inspiration",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          /// Quotes List
          ...quotes.map((quote) => _quoteItem(quote)).toList(),

          if (isLoadingMore)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF3B82F6),
                ),
              ),
            ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  /// Quote of the Day Card
  Widget _quoteOfDayCard() {
    if (quoteOfDay == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F2A56),
            Color(0xFF0B1E3D),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "❝",
            style: TextStyle(fontSize: 32, color: Color(0xFF3B82F6)),
          ),
          const SizedBox(height: 16),
          Text(
            quoteOfDay!['text'],
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "— ${quoteOfDay!['author']}",
            style: const TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {
                showShareBottomSheet(
                  context: context,
                  quote: quoteOfDay!['text'],
                  author: quoteOfDay!['author'],
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text("Share",
                  style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  /// Quote Item
  Widget _quoteItem(Map<String, dynamic> quote) {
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
          Text(
            "\"${quote['text']}\"",
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                quote['author'],
                style: const TextStyle(color: Colors.white60),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      quote['isFav']
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: quote['isFav']
                          ? Colors.redAccent
                          : Colors.white54,
                    ),
                    onPressed: () => _toggleFavorite(quote),
                  ),
                  IconButton(
                    icon: const Icon(Icons.share_outlined, color: Colors.white54),
                    onPressed: () {
                      showShareBottomSheet(
                        context: context,
                        quote: quote['text'],
                        author: quote['author'],
                      );
                    },
                  ),

                ],
              )
            ],
          ),
        ],
      ),
    );
  }

  void showShareBottomSheet({
    required BuildContext context,
    required String quote,
    required String author,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0B1220),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Share Quote",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              _shareOption(
                icon: Icons.text_fields,
                title: "Share as Text",
                onTap: () {
                  Navigator.pop(context);
                  shareQuoteText(quote, author);
                },
              ),

              _shareOption(
                icon: Icons.image_outlined,
                title: "Share as Image",
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ShareQuoteCardScreen(
                        quote: quote,
                        author: author,
                      ),
                    ),
                  );
                },
              ),

              _shareOption(
                icon: Icons.download_outlined,
                title: "Save Image to Device",
                onTap: () {
                  Navigator.pop(context);
                  // handled in card screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ShareQuoteCardScreen(
                        quote: quote,
                        author: author,
                        autoSave: true,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _shareOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: const Color(0xFF3B82F6)),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  void shareQuoteText(String quote, String author) {
    Share.share(
      '"$quote"\n\n— $author',
      subject: 'Inspirational Quote',
    );
  }



}
