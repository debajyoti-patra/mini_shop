import 'package:go_router/go_router.dart';

import '../views/cart_screen.dart';
import '../views/checkout_screen.dart';
import '../views/login_screen.dart';
import '../views/order_success_screen.dart';
import '../views/product_detail_screen.dart';
import '../views/products_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/products',
      builder: (context, state) => const ProductsScreen(),
    ),
    GoRoute(
      path: '/product/:id',
      builder: (context, state) => ProductDetailScreen(
        productId: int.parse(state.pathParameters['id']!),
      ),
    ),
    GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),
    GoRoute(
      path: '/checkout',
      builder: (context, state) => const CheckoutScreen(),
    ),
    GoRoute(
      path: '/success',
      builder: (context, state) =>
          OrderSuccessScreen(orderId: state.extra as String? ?? 'ORD-UNKNOWN'),
    ),
  ],
);
