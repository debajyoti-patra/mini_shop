import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/product.dart';
import '../services/api_service.dart';

abstract class ProductsEvent extends Equatable {
  const ProductsEvent();
  @override
  List<Object?> get props => [];
}

class ProductsRequested extends ProductsEvent {
  const ProductsRequested();
}

class ProductsSearched extends ProductsEvent {
  const ProductsSearched(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class ProductDetailsRequested extends ProductsEvent {
  const ProductDetailsRequested(this.id);
  final int id;
  @override
  List<Object?> get props => [id];
}

class ProductsState extends Equatable {
  const ProductsState({
    this.loading = false,
    this.products = const [],
    this.query = '',
    this.error = '',
    this.selectedProduct,
    this.detailLoading = false,
  });
  final bool loading, detailLoading;
  final List<Product> products;
  final String query, error;
  final Product? selectedProduct;
  ProductsState copyWith({
    bool? loading,
    List<Product>? products,
    String? query,
    String? error,
    Product? selectedProduct,
    bool? detailLoading,
  }) => ProductsState(
    loading: loading ?? this.loading,
    products: products ?? this.products,
    query: query ?? this.query,
    error: error ?? this.error,
    selectedProduct: selectedProduct ?? this.selectedProduct,
    detailLoading: detailLoading ?? this.detailLoading,
  );
  @override
  List<Object?> get props => [
    loading,
    products,
    query,
    error,
    selectedProduct,
    detailLoading,
  ];
}

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  ProductsBloc(this.api) : super(const ProductsState()) {
    on<ProductsRequested>((event, emit) async => _fetch('', emit));
    on<ProductsSearched>((event, emit) async => _fetch(event.query, emit));
    on<ProductDetailsRequested>((event, emit) async {
      emit(state.copyWith(detailLoading: true, error: ''));
      try {
        final product = await api.getProduct(event.id);
        emit(state.copyWith(detailLoading: false, selectedProduct: product));
      } catch (e) {
        emit(state.copyWith(detailLoading: false, error: e.toString()));
      }
    });
  }
  final ApiService api;
  Future<void> _fetch(String query, Emitter<ProductsState> emit) async {
    emit(state.copyWith(loading: true, query: query, error: ''));
    try {
      final products = await api.getProducts(query: query);
      emit(state.copyWith(loading: false, products: products, query: query));
    } catch (e) {
      emit(
        state.copyWith(
          loading: false,
          error: 'Unable to load products. Please check your connection and try again.',
        ),
      );
    }
  }
}
