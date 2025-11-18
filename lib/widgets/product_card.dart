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
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  widget.product.image,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 80,
                    height: 120,
                    color: AppColors.secondary.withOpacity(0.5),
                    child: const Center(
                      child: Icon(Icons.broken_image, color: AppColors.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.product.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors
                            .text, // KOREKSI: Gunakan AppColors.text (Putih)
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Price: \$${widget.product.price}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                icon: Icon(
                  isCart ? Icons.shopping_cart : Icons.shopping_cart_outlined,
                  color: isCart ? AppColors.error : AppColors.primary,
                  size: 30,
                ),
                onPressed: _toggleCart,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
