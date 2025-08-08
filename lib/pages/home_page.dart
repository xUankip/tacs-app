import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../model/place.dart';
import '../services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Place>> _futurePlaces;
  final ApiService _api = ApiService();
  int _selectedCategory = 0; // 0: Hotels, 1: Flights, 2: All

  @override
  void initState() {
    super.initState();
    _futurePlaces = _api.getAllPlaces();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF7B51D3), Color(0xFFA084DC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Hi Guy!',
                      style: TextStyle(
                          fontSize: 28,
                          color: Colors.white,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Where are you going next?',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 16),
                  // Search bar
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey),
                        SizedBox(width: 8),
                        Expanded(
                            child: Text('Search your destination',
                                style: TextStyle(color: Colors.grey))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Categories
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildCategoryButton(Icons.hotel, 'Hotels', 0),
                      _buildCategoryButton(Icons.flight, 'Flights', 1),
                      _buildCategoryButton(Icons.explore, 'All', 2),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            // Popular Destinations
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: const [
                    Text('Popular Destinations',
                        style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold))
                  ]),
            ),
            const SizedBox(height: 8),

            // List
            Expanded(
              child: FutureBuilder<List<Place>>(
                future: _futurePlaces,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline, size: 64, color: Colors.red),
                              const SizedBox(height: 16),
                              Text('Error: ${snapshot.error}', 
                                   textAlign: TextAlign.center,
                                   style: const TextStyle(fontSize: 16)),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _futurePlaces = _api.getAllPlaces();
                                  });
                                },
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ));
                  }
                  final places = snapshot.data!;
                  return Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: places.length,
                      itemBuilder: (context, index) {
                        final p = places[index];
                        return _buildPlaceCard(p);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryButton(IconData icon, String label, int idx) {
    final selected = idx == _selectedCategory;
    final colors = [
      Color(0xFFFDECDD),
      Color(0xFFFFE0E0),
      Color(0xFFD9FDE5),
    ];
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = idx),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? colors[idx] : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: selected ? Colors.black : Colors.grey, size: 28),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    color: selected ? Colors.black : Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceCard(Place p) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 16),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(p.imageUrl,
                height: 260, width: 200, fit: BoxFit.cover),
          ),
          // Heart icon
          Positioned(
            top: 12,
            right: 12,
            child: Icon(Icons.favorite, color: Colors.redAccent),
          ),
          // Name + rating
          Positioned(
            bottom: 16,
            left: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    RatingBarIndicator(
                      rating: p.rating,
                      itemBuilder: (context, _) =>
                      const Icon(Icons.star, color: Colors.amber),
                      itemCount: 5,
                      itemSize: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(p.rating.toString(),
                        style: const TextStyle(color: Colors.white)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
