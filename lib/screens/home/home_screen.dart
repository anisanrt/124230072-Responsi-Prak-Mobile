import 'package:flutter/material.dart';
import 'package:responsi_prak_mobile/models/product_model.dart';
import 'package:responsi_prak_mobile/services/api_service.dart';
import 'package:responsi_prak_mobile/screens/home/detail_product_screen.dart';
import 'package:responsi_prak_mobile/utils/colors.dart';
import 'package:responsi_prak_mobile/widgets/product_card.dart';
import 'package:responsi_prak_mobile/services/session_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final SessionService _sessionService = SessionService();
  late Future<List<ProductModel>> _productFuture;
  List<ProductModel> _productList = [];
  List<ProductModel> _filteredProductList = [];
  String _searchQuery = '';
  String _currentUsername = 'User';

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _productFuture = _fetchProducts();
  }

  Future<void> _loadUsername() async {
    final username = await _sessionService.getSessionUsername();
    setState(() {
      _currentUsername = username ?? 'User';
    });
  }

  Future<List<ProductModel>> _fetchProducts() async {
    try {
      final list = await _apiService.fetchProducts();
      _productList = list;
      _filteredProductList = list;
      return list;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
      return [];
    }
  }

  void _filterProduct(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredProductList = _productList;
      } else {
        _filteredProductList = _productList
            .where(
              (product) =>
                  product.title.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: 10.0,
            left: 16.0,
            right: 16.0,
            bottom: 8.0,
          ),
          child: Text(
            'Welcome To My Toko, $_currentUsername',
            style: TextStyle(
              color: AppColors.secondary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(16.0).copyWith(top: 8),
          child: TextField(
            onChanged: _filterProduct,
            style: const TextStyle(color: AppColors.text),
            decoration: InputDecoration(
              hintText: 'Search Product...',
              hintStyle: TextStyle(color: AppColors.text.withOpacity(0.7)),
              prefixIcon: const Icon(Icons.search, color: AppColors.primary),
              filled: true,
              fillColor: AppColors.secondary.withOpacity(0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25.0),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        if (_searchQuery.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 8.0),
            child: Text(
              'Searching for: "${_searchQuery}"',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),

        Expanded(
          child: FutureBuilder<List<ProductModel>>(
            future: _productFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Gagal memuat data: ${snapshot.error}',
                    style: const TextStyle(color: AppColors.error),
                  ),
                );
              }
              if (_filteredProductList.isEmpty) {
                return Center(
                  child: Text(
                    _searchQuery.isNotEmpty
                        ? 'Product "${_searchQuery}" tidak ditemukan.'
                        : 'Tidak ada data product tersedia.',
                    style: TextStyle(color: AppColors.text.withOpacity(0.7)),
                  ),
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16.0),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 5.0,
                  mainAxisSpacing: 20.0,
                  childAspectRatio: 0.8,
                ),
                itemCount: _filteredProductList.length,
                itemBuilder: (context, index) {
                  final product = _filteredProductList[index];
                  return ProductCard(
                    product: product,
                    onDetailTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DetailProductScreen(product: product),
                        ),
                      );
                      setState(() {});
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
