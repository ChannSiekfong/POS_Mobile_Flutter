import '../model/cart.dart';
import '../model/cart_item.dart';
import '../model/product.dart';
import '../model/sale.dart';
import '../model/sale_item.dart';
import 'inventory_service.dart';

class SalesService {
  final InventoryService inventory;
  Cart _cart = Cart();
  final List<Sale> _sales = [];
  int _nextSaleNumber = 1;

  SalesService({required this.inventory});

  Cart get cart {
    return _cart;
  }

  List<Sale> get sales {
    List<Sale> newestFirst = [];
    for (int index = _sales.length - 1; index >= 0; index--) {
      newestFirst.add(_sales[index]);
    }
    return newestFirst;
  }

  void addToCart(String productId, {int quantity = 1}) {
    if (quantity <= 0) {
      throw Exception('The quantity must be greater than zero.');
    }
    Product product = inventory.getProduct(productId);
    List<CartItem> items = _cart.items;

    int index = -1; // this inedex -1 mean that produt is not found yet
    for (int i = 0; i < items.length; i++) {
      // this is loop is searching for the every item that in on the list
      // For example, Water is at index 0.
      // If Water is not found, the index remains -1.
      // If Milk is found, its index is 1.
      // If Noodles are found, their index is 2.

      if (items[i].product.id == productId) {
        // Check whether the current product ID matches the product ID we are looking for.
        // Example:
        // Product ID P001 = Water.
        // Find Water at index 0.
        // Save index = 0.

        index =
            i; // Save the current position of the product when its ID matches
        break; // stop searching because we found the product in the cart
      }
    }

    bool productExist = index != -1;
    // this to check the product is found or not
    // 1 != -1 means the product is found, true
    // -1 != -1 means the product is not found, false

    if (productExist) {
      // if the productExist is true, it mean the product is already in the cart
      // if the productExist is false, it mean the product is not in the cart yet

      // Example:
      // + -> Add more products to the cart.
      // Water increases from 5 to 6 when the customer adds 1 more Water.

      // - -> Remove products from the cart.
      // Water decreases from 5 to 4 when the customer removes 1 Water.
      int newQuantity = items[index].quantity + quantity;
      _checkStock(product, newQuantity);
      // Check whether the store has enough stock for the customer's purchase.
      // Example:
      // Store has 20 Water in stock.
      // Customer wants to add 3 Water to the cart.
      // _checkStock(water, 3) checks whether 3 Water are available.
      // If enough stock is available, the customer can proceed.
      items[index] = CartItem(product: product, quantity: newQuantity);
      // Create a new CartItem and add it to the cart.
      // Example: Add 3 Water to the cart.
      // Update the cart with the latest items.
    } else {
      _checkStock(product, quantity);
      items.add(CartItem(product: product, quantity: quantity));
      // If the product does not exist in the cart:
      // Check whether enough stock is available.
      // Create a new CartItem.
      // Add the product to the cart.
    }
    _cart = Cart(items: items);
    // Create/update the cart using the latest items list.
    // Example: The cart now contains 2 Water and 3 Milk.
  }

  void updateCartQuantity(String productId, int quantity) {
    if (quantity < 0) {
      throw Exception('The quantity cannot be negative.');
    }
    List<CartItem> items = _cart.items;
    for (int index = 0; index < items.length; index++) {
      CartItem item = items[index];
      if (item.product.id == productId) {
        if (quantity == 0) {
          items.removeAt(index);
        } else {
          Product product = inventory.getProduct(productId);
          _checkStock(product, quantity);
          items[index] = CartItem(product: item.product, quantity: quantity);
        }
        _cart = Cart(items: items);
        return;
      }
    }
    throw Exception('This product is not in the cart.');
  }

  Sale checkout({required int cashReceivedCents}) {
    if (_cart.isEmpty) {
      throw Exception('The cart is empty.');
    }
    if (cashReceivedCents < _cart.totalCents) {
      throw Exception('The cash received must cover the cart total.');
    }

    List<SaleItem> receiptItems = [];
    for (CartItem item in _cart.items) {
      SaleItem receiptItem = SaleItem(
        productId: item.product.id,
        productName: item.product.name,
        unitPriceCents: item.product.priceCents,
        quantity: item.quantity,
      );
      receiptItems.add(receiptItem);
    }

    String saleId = 'TRX-${_nextSaleNumber.toString().padLeft(4, '0')}';
    Sale sale = Sale(
      id: saleId,
      completedAt: DateTime.now(),
      items: receiptItems,
      cashReceivedCents: cashReceivedCents,
    );

    inventory.deductStock(_cart);
    _sales.add(sale);
    _nextSaleNumber = _nextSaleNumber + 1;
    _cart = Cart();
    return sale;
  }

  void _checkStock(Product product, int quantity) {
    if (!product.isAvailable) {
      throw Exception('${product.name} is not available for sale.');
    }
    if (quantity > product.stockQuantity) {
      throw Exception('Not enough stock for ${product.name}.');
    }
  }
}
