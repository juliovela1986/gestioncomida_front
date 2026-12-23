class ExpirationManagementResponse {
  final String ticketId;
  final List<ProductToManage> products;

  ExpirationManagementResponse({
    required this.ticketId,
    required this.products,
  });

  factory ExpirationManagementResponse.fromJson(Map<String, dynamic> json) {
    return ExpirationManagementResponse(
      ticketId: json['ticketId'] as String? ?? '',
      products: (json['products'] as List? ?? [])
          .map((p) => ProductToManage.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ProductToManage {
  final String ticketLineId;
  final String productName;
  final double newQuantity;
  final String newInventoryItemId;
  final List<ExistingLot> existingLots;
  final bool? isPerishable;
  final DateTime? suggestedExpirationDate;
  final DateTime? suggestedAlertDate;
  final String? estimateSource;
  final String? suggestedLocationId;
  final String? locationSource;

  ProductToManage({
    required this.ticketLineId,
    required this.productName,
    required this.newQuantity,
    required this.newInventoryItemId,
    required this.existingLots,
    this.isPerishable,
    this.suggestedExpirationDate,
    this.suggestedAlertDate,
    this.estimateSource,
    this.suggestedLocationId,
    this.locationSource,
  });

  factory ProductToManage.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      if (value is String && value.isNotEmpty) {
        return DateTime.tryParse(value);
      }
      return null;
    }

    return ProductToManage(
      ticketLineId: json['ticketLineId'] as String? ?? '',
      productName: json['productName'] as String? ?? 'Sin nombre',
      newQuantity: (json['newQuantity'] as num?)?.toDouble() ?? 0.0,
      newInventoryItemId: json['newInventoryItemId'] as String? ?? '',
      existingLots: (json['existingLots'] as List? ?? [])
          .map((l) => ExistingLot.fromJson(l as Map<String, dynamic>))
          .toList(),
      isPerishable: json['isPerishable'] as bool?,
      suggestedExpirationDate: parseDate(json['suggestedExpirationDate']),
      suggestedAlertDate: parseDate(json['suggestedAlertDate']),
      estimateSource: json['estimateSource'] as String?,
      suggestedLocationId: json['suggestedLocationId'] as String?,
      locationSource: json['locationSource'] as String?,
    );
  }
}

class ExistingLot {
  final String inventoryItemId;
  final String expirationDate;
  final double quantity;

  ExistingLot({
    required this.inventoryItemId,
    required this.expirationDate,
    required this.quantity,
  });

  factory ExistingLot.fromJson(Map<String, dynamic> json) {
    return ExistingLot(
      inventoryItemId: json['inventoryItemId'] as String? ?? '',
      expirationDate: json['expirationDate'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
