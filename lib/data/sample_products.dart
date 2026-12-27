import '../model/product.dart';
import '../service/inventory_service.dart';

void loadSampleProducts(InventoryService inventory) {
  inventory.addProduct(
    Product(
      id: 'BEV-001',
      name: 'Mineral Water',
      category: 'Beverages',
      priceCents: 75,
      stockQuantity: 24,
    ),
  );
  inventory.addProduct(
    Product(
      id: 'BEV-002',
      name: 'Coca-Cola',
      category: 'Beverages',
      priceCents: 125,
      stockQuantity: 18,
    ),
  );
  inventory.addProduct(
    Product(
      id: 'SNK-001',
      name: 'Potato Chips',
      category: 'Snacks',
      priceCents: 150,
      stockQuantity: 12,
    ),
  );
}
