class Order {
  final String id;
  final String customerId;
  final String customerName;
  final DateTime orderDate;
  final DateTime? deliveryDate;
  final double totalAmount;
  final List<OrderItem> items;
  final String? notes;
  final String? trackingId;
  final List<OrderStatusUpdate> statusUpdates;

  Order({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.orderDate,
    this.deliveryDate,
    required this.totalAmount,
    required this.items,
    this.notes,
    this.trackingId,
    required this.statusUpdates,
  });
}

class OrderItem {
  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? unit;

  OrderItem({required this.productId, required this.productName, required this.quantity, required this.unitPrice, required this.totalPrice, this.unit});
}

class OrderStatusUpdate {
  final DateTime timestamp;
  final String? notes;

  OrderStatusUpdate({required this.timestamp, this.notes});
}
