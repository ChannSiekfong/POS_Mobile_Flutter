import '../model/product.dart';
import '../service/inventory_service.dart';

void loadSampleProducts(InventoryService inventory) {
  inventory.addProduct(
    Product(
      id: 'BEV-001',
      name: 'Mineral Water',
      category: 'Beverages',
      price: 0.75,
      stockQuantity: 24,
    ),
  );
  inventory.addProduct(
    Product(
      id: 'BEV-002',
      name: 'Coca-Cola',
      category: 'Beverages',
      price: 1.25,
      stockQuantity: 18,
    ),
  );
  inventory.addProduct(
    Product(
      id: 'SNK-001',
      name: 'Potato Chips',
      category: 'Snacks',
      price: 1.50,
      stockQuantity: 12,
    ),
  );
}
