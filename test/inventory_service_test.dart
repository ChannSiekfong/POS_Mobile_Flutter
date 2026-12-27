import 'package:test/test.dart';
import 'package:pos_mobile/model/cart.dart';
import 'package:pos_mobile/model/cart_item.dart';
import 'package:pos_mobile/model/product.dart';
import 'package:pos_mobile/service/inventory_service.dart';

Product product({
  String id = 'water',
  String name = 'Mineral Water',
  String category = 'Beverages',
  double price = 0.75,
  int stock = 24,
}) {
  return Product(
    id: id,
    name: name,
    category: category,
    price: price,
    stockQuantity: stock,
  );
}

void main() {
  var inventory = InventoryService();

  setUp(() {
    inventory = InventoryService();
  });

  test('adds a product and finds it by ID', () {
    inventory.addProduct(product());

    expect(inventory.getProduct('water').price, 0.75);
    expect(inventory.products.length, 1);
  });

  test('rejects a duplicate product ID', () {
    inventory.addProduct(product());

    expect(() => inventory.addProduct(product(price: 1.00)), throwsException);
    expect(inventory.getProduct('water').price, 0.75);
  });

  test('updates an existing product', () {
    inventory.addProduct(product());
    inventory.updateProduct(
      Product(
        id: 'water',
        name: 'Spring Water',
        category: 'Other',
        price: 1.00,
        stockQuantity: 24,
        isAvailable: false,
      ),
    );

    Product updated = inventory.getProduct('water');
    expect(updated.name, 'Spring Water');
    expect(updated.price, 1.00);
    expect(updated.isAvailable, false);
  });

  test('deducts all remaining units down to zero', () {
    inventory.addProduct(product(stock: 2));

    Cart cart = Cart(
      items: [CartItem(product: inventory.getProduct('water'), quantity: 2)],
    );
    inventory.deductStock(cart);

    expect(inventory.getProduct('water').stockQuantity, 0);
  });
}
