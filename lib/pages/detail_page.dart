import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/meal_model.dart';
import '../services/api_service.dart';
import '../hive/favorite_meal.dart';

class DetailPage extends StatefulWidget {
  final String mealId;
  const DetailPage({super.key, required this.mealId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Meal? _meal;
  bool _isLoading = true;
  String? _errorMessage;
  late Box<FavoriteMeal> _favBox;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _favBox = Hive.box<FavoriteMeal>('favorites');
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final meal = await ApiService.getMealById(widget.mealId);
      final isFav = _favBox.containsKey(widget.mealId);
      setState(() {
        _meal = meal;
        _isFavorite = isFav;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal memuat detail resep.';
        _isLoading = false;
      });
    }
  }

  void _toggleFavorite() {
    if (_meal == null) return;

    if (_isFavorite) {
      // Hapus dari favorit
      _favBox.delete(widget.mealId);
      setState(() => _isFavorite = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dihapus dari favorit'),
          backgroundColor: Colors.grey,
          duration: Duration(seconds: 1),
        ),
      );
    } else {
      // Tambah ke favorit
      _favBox.put(
        widget.mealId,
        FavoriteMeal(
          idMeal: _meal!.idMeal,
          strMeal: _meal!.strMeal,
          strMealThumb: _meal!.strMealThumb,
        ),
      );
      setState(() => _isFavorite = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ditambahkan ke favorit ❤️'),
          backgroundColor: Color(0xFFF4A623),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Color(0xFFF4A623)),
              SizedBox(height: 12),
              Text('Memuat detail resep...'),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text(_errorMessage!),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchDetail,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final meal = _meal!;

    return CustomScrollView(
      slivers: [
        // AppBar dengan gambar
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          backgroundColor: const Color(0xFFF4A623),
          flexibleSpace: FlexibleSpaceBar(
            background: CachedNetworkImage(
              imageUrl: meal.strMealThumb,
              fit: BoxFit.cover,
            ),
          ),
        ),

        // Konten detail
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nama resep
                Text(
                  meal.strMeal,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 12),

                // Badge kategori & asal negara
                Wrap(
                  spacing: 8,
                  children: [
                    if (meal.strCategory != null)
                      _Badge(
                        icon: Icons.category_outlined,
                        label: meal.strCategory!,
                      ),
                    if (meal.strArea != null)
                      _Badge(
                        icon: Icons.location_on_outlined,
                        label: meal.strArea!,
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                // Tombol Favorit
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _toggleFavorite,
                    icon: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                    ),
                    label: Text(
                      _isFavorite ? 'Hapus dari Favorit' : 'Tambah ke Favorit',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _isFavorite ? Colors.red[400] : const Color(0xFFF4A623),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Bahan-bahan
                const Text(
                  'Bahan-bahan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 12),
                ...List.generate(
                  meal.ingredients.length,
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Icon(
                            Icons.circle,
                            size: 8,
                            color: Color(0xFFF4A623),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${meal.measures[i]} ${meal.ingredients[i]}'.trim(),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Cara Memasak
                const Text(
                  'Cara Memasak',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 12),
                if (meal.strInstructions != null)
                  ..._buildInstructionSteps(meal.strInstructions!),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Memisahkan instruksi menjadi langkah-langkah berdasarkan baris baru
  List<Widget> _buildInstructionSteps(String instructions) {
    // Bersihkan dan pisahkan per baris/paragraf
    final steps = instructions
        .split(RegExp(r'\n+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return List.generate(steps.length, (i) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFF4A623).withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${i + 1}',
                  style: const TextStyle(
                    color: Color(0xFFF4A623),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                steps[i],
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: Color(0xFF3D3D3D),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Badge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF4A623).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFF4A623).withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFFF4A623)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFFF4A623),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
