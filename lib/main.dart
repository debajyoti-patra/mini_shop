import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mini_shop/firebase_options.dart';

import 'controllers/auth_bloc.dart';
import 'controllers/cart_cubit.dart';
import 'controllers/products_bloc.dart';
import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/cart_storage.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService.initialize();
  final api = ApiService();
  final authService = AuthService(api);
  final cartStorage = CartStorage();
  await cartStorage.init();

  runApp(
    MiniShopApp(api: api, authService: authService, cartStorage: cartStorage),
  );
}

class MiniShopApp extends StatelessWidget {
  const MiniShopApp({
    super.key,
    required this.api,
    required this.authService,
    required this.cartStorage,
  });
  final ApiService api;
  final AuthService authService;
  final CartStorage cartStorage;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: api),
        RepositoryProvider.value(value: authService),
        RepositoryProvider.value(value: cartStorage),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                AuthBloc(authService)..add(const AuthSessionRequested()),
          ),
          BlocProvider(
            create: (_) => ProductsBloc(api)..add(const ProductsRequested()),
          ),
          BlocProvider(create: (_) => CartCubit(cartStorage)..loadCart()),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (_, _) => MaterialApp.router(
            title: 'MiniShop',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            routerConfig: appRouter,
          ),
        ),
      ),
    );
  }
}
