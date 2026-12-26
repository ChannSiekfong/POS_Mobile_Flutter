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
  inventory.addProduct(
    Product(
      id: 'BEV-003',
      name: 'Orange Juice',
      category: 'Beverages',
      priceCents: 200,
      stockQuantity: 0,
      isAvailable: false,
    ),
  );
  inventory.addProduct(
    Product(
      id: 'BEV-004',
      name: 'Fresh Milk',
      category: 'Beverages',
      priceCents: 175,
      stockQuantity: 8,
    ),
  );
  inventory.addProduct(
    Product(
      id: 'SNK-002',
      name: 'Instant Noodles',
      category: 'Snacks',
      priceCents: 60,
      stockQuantity: 32,
    ),
  );
  inventory.addProduct(
    Product(
      id: 'BEV-005',
      name: 'Iced Coffee',
      category: 'Beverages',
      priceCents: 150,
      stockQuantity: 16,
    ),
  );
  inventory.addProduct(
    Product(
      id: 'SNK-003',
      name: 'Butter Biscuits',
      category: 'Snacks',
      priceCents: 100,
      stockQuantity: 20,
    ),
  );
}
