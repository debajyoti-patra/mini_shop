import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/cart_storage.dart';

class CartState extends Equatable {
  const CartState({this.items = const {}, this.loading = false});
  final Map<int, CartItem> items;
  final bool loading;
  int get itemCount => items.values.fold(0, (sum, item) => sum + item.quantity);
  double get total => items.values.fold(0, (sum, item) => sum + item.lineTotal);
  @override
  List<Object?> get props => [items, loading];
}

class CartCubit extends Cubit<CartState> {
  CartCubit(this.storage) : super(const CartState());
  final CartStorage storage;
  Future<void> loadCart() async {
    emit(const CartState(loading: true));
    emit(CartState(items: await storage.load()));
  }

  Future<void> add(Product product) async {
    final next = Map<int, CartItem>.from(state.items);
    final existing = next[product.id];
    next[product.id] = existing == null
        ? CartItem(product: product, quantity: 1)
        : existing.copyWith(quantity: existing.quantity + 1);
    await _save(next);
  }

  Future<void> increment(int id) async {
    final item = state.items[id];
    if (item == null) return;
    if (item.quantity >= item.product.stock) return;
    final next = Map<int, CartItem>.from(state.items)
      ..[id] = item.copyWith(quantity: item.quantity + 1);
    await _save(next);
  }

  Future<void> decrement(int id) async {
    final item = state.items[id];
    if (item == null) return;
    if (item.quantity <= 1) {
      await remove(id);
      return;
    }
    final next = Map<int, CartItem>.from(state.items)
      ..[id] = item.copyWith(quantity: item.quantity - 1);
    await _save(next);
  }

  Future<void> remove(int id) async {
    final next = Map<int, CartItem>.from(state.items)..remove(id);
    await _save(next);
  }

  Future<void> clear() async {
    await storage.clear();
    emit(const CartState());
  }

  Future<void> _save(Map<int, CartItem> next) async {
    await storage.save(next);
    emit(CartState(items: next));
  }
}
