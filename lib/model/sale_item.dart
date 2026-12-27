class SaleItem {
  final String productId;
  final String productName;
  final double unitprice;
  final int quantity;

  SaleItem({
    required this.productId,
    required this.productName,
    required this.unitprice,
    required this.quantity,
  }) {
    if (productId.isEmpty || productName.isEmpty) {
      throw Exception('Receipt needs a product ID and name.');
    }
    if (!unitprice.isFinite || unitprice <= 0 || quantity <= 0) {
      throw Exception('Price and quantity must be greater than zero.');
    }
  }

  double get total {
    return double.parse((unitprice * quantity).toStringAsFixed(2));
  }
}
