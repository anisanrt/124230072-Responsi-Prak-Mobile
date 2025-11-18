import 'package:flutter/material.dart';
import 'package:responsi_prak_mobile/models/product_model.dart';
import 'package:responsi_prak_mobile/utils/colors.dart';
import 'package:responsi_prak_mobile/services/cart_service.dart';
import 'package:responsi_prak_mobile/services/api_service.dart';

class DetailProductScreen extends StatefulWidget {
  final ProductModel product;

  const DetailProductScreen({super.key, required this.product});

  @override
  State<DetailProductScreen> createState() => _DetailProductScreenState();
}

class _DetailProductScreenState extends State<DetailProductScreen> {
  late ProductModel _productData;
  bool _isLoadingDetail = false;
  bool _isCart = false;

  final CartService _cartService = CartService();
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _productData = widget.product;
    _checkAndFetchDetail();
    _checkCartStatus();
  }

  Future<void> _checkAndFetchDetail() async {
    if (_productData.description.isEmpty) {
      setState(() {
        _isLoadingDetail = true;
      });

      try {
        final fullData = await _apiService.fetchProductsDetail(_productData.id);

        if (fullData != null) {
          setState(() {
            _productData = fullData;
            _isLoadingDetail = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoadingDetail = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal memuat detail lengkap anime: $e')),
          );
        }
      }
    }
  }

  Future<void> _checkCartStatus() async {
    _isCart = await _cartService.isCart(_productData.id);
    setState(() {});
  }

  Future<void> _toggleCart() async {
    await _cartService.toggleCart(_productData);
    await _checkCartStatus();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isCart ? 'Ditambahkan ke Keranjang!' : 'Dihapus dari Keranjang.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 400.0,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.secondary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.text),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                _productData.image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.secondary,
                  child: const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: AppColors.primary,
                      size: 50,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _productData.title,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            _isCart
                                ? Icons.shopping_cart
                                : Icons.shopping_cart_outlined,
                            color: _isCart
                                ? AppColors.error
                                : AppColors.primary,
                            size: 30,
                          ),
                          onPressed: _toggleCart,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Score
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 20),
                        const SizedBox(width: 5),
                        Text(
                          'Price: ${_productData.price}',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 30, color: AppColors.secondary),

                    if (_isLoadingDetail)
                      Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Category',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Description',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _productData.description,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 50),
                        ],
                      ),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.secondary,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: AppColors.text)),
          ),
        ],
      ),
    );
  }
}
