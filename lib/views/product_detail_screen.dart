import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../controllers/cart_cubit.dart';
import '../controllers/products_bloc.dart';
import '../core/app_theme.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});
  final int productId;
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<ProductsBloc>().add(
        ProductDetailsRequested(widget.productId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Product details'),
      actions: [
        IconButton(
          onPressed: () => context.go('/cart'),
          icon: const Icon(Icons.shopping_bag_outlined),
        ),
      ],
    ),
    body: BlocBuilder<ProductsBloc, ProductsState>(
      builder: (context, state) {
        final product = state.selectedProduct;
        if (state.detailLoading ||
            (product == null || product.id != widget.productId)) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.error.isNotEmpty) return Center(child: Text(state.error));
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 290.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22.r),
                      ),
                      child: CachedNetworkImage(
                        imageUrl: product.thumbnail,
                        fit: BoxFit.contain,
                        errorWidget: (_, _, _) => const Icon(
                          Icons.image_not_supported_outlined,
                          size: 50,
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      product.category.toUpperCase(),
                      style: TextStyle(
                        color: AppTheme.blue,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(height: 7.h),
                    Text(
                      product.title,
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.navy,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber),
                        Text(
                          ' ${product.rating.toStringAsFixed(1)}  •  ${product.stock} in stock',
                          style: TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 13.sp,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Text(
                          '\$${product.discountedPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 25.sp,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (product.discountPercentage > 0) ...[
                          SizedBox(width: 10.w),
                          Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 22.h),
                    Text(
                      'About this product',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      product.description,
                      style: TextStyle(
                        height: 1.6,
                        color: Colors.blueGrey,
                        fontSize: 14.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 12.h),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.go('/cart'),
                        child: const Text('View cart'),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: product.stock <= 0
                            ? null
                            : () async {
                                await context.read<CartCubit>().add(product);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Added to cart'),
                                    ),
                                  );
                                }
                              },
                        child: const Text('Add to cart'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
