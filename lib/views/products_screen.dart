import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../controllers/auth_bloc.dart';
import '../controllers/cart_cubit.dart';
import '../controllers/products_bloc.dart';
import '../core/app_theme.dart';
import 'widgets/product_card.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) context.read<ProductsBloc>().add(ProductsSearched(value));
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MiniShop',
            style: TextStyle(
              fontSize: 21.sp,
              fontWeight: FontWeight.w900,
              color: AppTheme.navy,
            ),
          ),
          Text(
            'Find your everyday essentials',
            style: TextStyle(fontSize: 10.sp, color: Colors.blueGrey),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () => context.go('/cart'),
          icon: BlocBuilder<CartCubit, CartState>(
            builder: (_, cart) => Badge(
              label: Text('${cart.itemCount}'),
              isLabelVisible: cart.itemCount > 0,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
        ),
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            // TODO: implement listener
            if (state.status == AuthStatus.unauthenticated) {
              context.go('/login');
            }
          },
          child: PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'logout') {
                context.read<AuthBloc>().add(const AuthLogoutRequested());
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 12.h),
          child: TextField(
            controller: _search,
            onChanged: _onSearch,
            decoration: InputDecoration(
              hintText: 'Search products...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: () {
                  _search.clear();
                  context.read<ProductsBloc>().add(const ProductsSearched(''));
                },
                icon: const Icon(Icons.close),
              ),
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<ProductsBloc, ProductsState>(
            builder: (context, state) {
              if (state.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.error.isNotEmpty) {
                return _message(
                  state.error,
                  () => context.read<ProductsBloc>().add(
                    ProductsSearched(_search.text),
                  ),
                );
              }
              if (state.products.isEmpty) {
                return _message('No products found. Try another search.', () {
                  _search.clear();
                  context.read<ProductsBloc>().add(const ProductsSearched(''));
                });
              }
              return RefreshIndicator(
                onRefresh: () async => context.read<ProductsBloc>().add(
                  ProductsSearched(_search.text),
                ),
                child: GridView.builder(
                  padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 24.h),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: MediaQuery.sizeOf(context).width > 650
                        ? 3
                        : 2,
                    childAspectRatio: .70,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 12.h,
                  ),
                  itemCount: state.products.length,
                  itemBuilder: (_, index) => ProductCard(
                    product: state.products[index],
                    onTap: () =>
                        context.push('/product/${state.products[index].id}'),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
  Widget _message(String message, VoidCallback retry) => Center(
    child: Padding(
      padding: EdgeInsets.all(28.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 44,
            color: Colors.blueGrey,
          ),
          SizedBox(height: 12.h),
          Text(message, textAlign: TextAlign.center),
          SizedBox(height: 14.h),
          OutlinedButton(onPressed: retry, child: const Text('Try again')),
        ],
      ),
    ),
  );
}
