import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../controllers/auth_bloc.dart';
import '../controllers/cart_cubit.dart';
import '../core/app_theme.dart';
import '../services/api_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  bool _submitting = false;
  @override
  void initState() {
    super.initState();
    final user = context.read<AuthBloc>().state.user;
    _name.text = user?.fullName ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (_submitting || !_key.currentState!.validate()) return;
    final cart = context.read<CartCubit>().state;
    if (cart.items.isEmpty) return;
    setState(() => _submitting = true);
    try {
      final userId = context.read<AuthBloc>().state.user?.id ?? 1;
      await context.read<ApiService>().createDemoCart(
        userId: userId,
        products: cart.items.values
            .map((e) => {'id': e.product.id, 'quantity': e.quantity})
            .toList(),
      );
      final orderId =
          'ORD${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}${Random().nextInt(90) + 10}';
      await context.read<CartCubit>().clear();
      if (mounted) context.go('/success', extra: orderId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not submit order. Please retry. $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Checkout')),
    body: BlocBuilder<CartCubit, CartState>(
      builder: (context, cart) => Form(
        key: _key,
        child: ListView(
          padding: EdgeInsets.all(20.w),
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Delivery details',
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 18.h),
                  _field(
                    'Full name',
                    _name,
                    Icons.person_outline,
                    validator: (v) => v == null || v.trim().length < 2
                        ? 'Enter your full name'
                        : null,
                  ),
                  SizedBox(height: 14.h),
                  _field(
                    'Phone number',
                    _phone,
                    Icons.phone_outlined,
                    keyboard: TextInputType.phone,
                    validator: (v) =>
                        v == null ||
                            !RegExp(r'^\+?[0-9]{10,15}$').hasMatch(v.trim())
                        ? 'Enter a valid phone number'
                        : null,
                  ),
                  SizedBox(height: 14.h),
                  _field(
                    'Delivery address',
                    _address,
                    Icons.location_on_outlined,
                    maxLines: 3,
                    validator: (v) => v == null || v.trim().length < 10
                        ? 'Enter a complete delivery address'
                        : null,
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Payment method',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF1FF),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: const Icon(
                          Icons.payments_outlined,
                          color: AppTheme.blue,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cash on Delivery',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Pay when your order arrives',
                              style: TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.check_circle, color: Colors.green),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Order total',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '\$${cart.total.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.navy,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 22.h),
            ElevatedButton(
              onPressed: _submitting || cart.items.isEmpty ? null : _placeOrder,
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Place COD order'),
            ),
            SizedBox(height: 12.h),
            Text(
              'Your order is simulated for this assignment. No payment will be collected.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.blueGrey, fontSize: 11.sp),
            ),
          ],
        ),
      ),
    ),
  );
  Widget _field(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType? keyboard,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboard,
    maxLines: maxLines,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 19),
    ),
  );
}
