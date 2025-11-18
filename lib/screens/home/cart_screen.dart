import 'package:flutter/material.dart';
import 'package:responsi_prak_mobile/models/product_model.dart';
import 'package:responsi_prak_mobile/services/cart_service.dart';
import 'package:responsi_prak_mobile/utils/colors.dart';
import 'package:responsi_prak_mobile/screens/home/detail_product_screen.dart';
import 'package:responsi_prak_mobile/widgets/product_card.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartService _cartService = CartService();
  late Future<List<ProductModel>> _cartFuture;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  void _loadCart() {
    setState(() {
      _cartFuture = _cartService.getAllCart();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 8.0),
          child: Text(
            'My Cart',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),

        Expanded(
          child: FutureBuilder<List<ProductModel>>(
            future: _cartFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error loading cart: ${snapshot.error}',
                    style: const TextStyle(color: AppColors.error),
                  ),
                );
              }

              final List<ProductModel> cart = snapshot.data ?? [];

              if (cart.isEmpty) {
                return Center(
                  child: Text(
                    'Belum ada anime di daftar cart.',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.text.withOpacity(0.7),
                    ),
                  ),
                );
              }

              return ListView.builder(
                itemCount: cart.length,
                itemBuilder: (context, index) {
                  final product = cart[index];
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
                      _loadCart();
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
