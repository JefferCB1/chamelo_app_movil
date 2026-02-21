import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/home/data/models/product_model.dart';
import '../../features/cart/data/models/cart_item_model.dart';

// ─── Products ───
final productsProvider = Provider<List<ProductModel>>((ref) {
  return chameloCatalog;
});

final categoriesProvider = Provider<List<String>>((ref) {
  return productCategories;
});

final bestsellersProvider = Provider<List<ProductModel>>((ref) {
  return chameloCatalog.where((p) => p.isBestseller).toList();
});

// ─── Search ───
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) {
    state = query;
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

class SelectedCategoryNotifier extends Notifier<String> {
  @override
  String build() => 'All';

  void select(String category) {
    state = category;
  }
}

final selectedCategoryProvider =
    NotifierProvider<SelectedCategoryNotifier, String>(
      SelectedCategoryNotifier.new,
    );

final filteredProductsProvider = Provider<List<ProductModel>>((ref) {
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final category = ref.watch(selectedCategoryProvider);

  var products = chameloCatalog;

  if (category != 'All') {
    products = products.where((p) => p.category == category).toList();
  }

  if (query.isNotEmpty) {
    products = products
        .where(
          (p) =>
              p.name.toLowerCase().contains(query) ||
              p.category.toLowerCase().contains(query),
        )
        .toList();
  }

  return products;
});

// ─── Cart ───
class CartNotifier extends Notifier<List<CartItemModel>> {
  @override
  List<CartItemModel> build() => [];

  void addItem(ProductModel product) {
    final existingIndex = state.indexWhere(
      (item) => item.productId == product.id,
    );
    if (existingIndex >= 0) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == existingIndex)
            state[i].copyWith(quantity: state[i].quantity + 1)
          else
            state[i],
      ];
    } else {
      state = [
        ...state,
        CartItemModel(
          productId: product.id,
          name: product.name,
          imageUrl: product.imageUrl,
          price: product.price,
        ),
      ];
    }
  }

  void removeItem(String productId) {
    state = state.where((item) => item.productId != productId).toList();
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }
    state = [
      for (final item in state)
        if (item.productId == productId)
          item.copyWith(quantity: quantity)
        else
          item,
    ];
  }

  void clearCart() {
    state = [];
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItemModel>>(
  CartNotifier.new,
);

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (sum, item) => sum + item.quantity);
});

final cartSubtotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider).fold(0.0, (sum, item) => sum + item.total);
});

// ─── Checkout ───
class CheckoutStepNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setStep(int step) {
    state = step;
  }
}

final checkoutStepProvider = NotifierProvider<CheckoutStepNotifier, int>(
  CheckoutStepNotifier.new,
);
