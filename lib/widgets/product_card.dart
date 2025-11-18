import 'package:flutter/material.dart';
import 'package:responsi_prak_mobile/models/product_model.dart';
import 'package:responsi_prak_mobile/services/cart_service.dart';
import 'package:responsi_prak_mobile/utils/colors.dart';

class ProductCard extends StatefulWidget {
  final ProductModel product;
  final VoidCallback onDetailTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onDetailTap,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool isCart = false;
  final CartService _cartService = CartService();

  @override
  void initState() {
    super.initState();
    _checkCartStatus();
  }

  @override
  void didUpdateWidget(covariant ProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkCartStatus();
  }

  Future<void> _checkCartStatus() async {
    isCart = await _cartService.isCart(widget.product.id);
    setState(() {});
  }

  Future<void> _toggleCart() async {
    await _cartService.toggleCart(widget.product);
    await _checkCartStatus();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isCart ? 'Dihapus dari Keranjang.' : 'Ditambahkan ke Keranjang!',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.secondary,
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: widget.onDetailTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    widget.product.image,
                    width: double.infinity,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: double.infinity,
                      height: 120,
                      color: AppColors.secondary.withOpacity(0.5),
                      child: const Center(
                        child: Icon(
                          Icons.broken_image,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                widget.product.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.background,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '\$${widget.product.price}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.background,
                    ),
                  ),

                  IconButton(
                    icon: Icon(
                      isCart
                          ? Icons.shopping_cart
                          : Icons.shopping_cart_outlined,
                      color: isCart ? AppColors.error : AppColors.primary,
                      size: 24,
                    ),
                    onPressed: _toggleCart,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
