class GroupedInventoryResponse {
  final String? catalogProductId;
  final String productName;
  final String? productBrand;
  /// SCRUM-192: categoría de catálogo (null/vacío → Sin categoría).
  final String? category;
  final double totalQuantity;
  final int lotCount;
  final String? nextExpirationDate;
  final List<LotDetail> lots;

  GroupedInventoryResponse({
    this.catalogProductId,
    required this.productName,
    this.productBrand,
    this.category,
    required this.totalQuantity,
    required this.lotCount,
    this.nextExpirationDate,
    required this.lots,
  });

  String get categoryOrUncategorized {
    final c = category?.trim();
    if (c == null || c.isEmpty) return 'Sin categoría';
    return c;
  }

  factory GroupedInventoryResponse.fromJson(Map<String, dynamic> json) {
    return GroupedInventoryResponse(
      catalogProductId: json['catalogProductId'] as String?,
      productName: json['productName'] as String? ?? 'Sin nombre',
      productBrand: json['productBrand'] as String?,
      category: json['category'] as String?,
      totalQuantity: (json['totalQuantity'] as num?)?.toDouble() ?? 0.0,
      lotCount: json['lotCount'] as int? ?? 0,
      nextExpirationDate: json['nextExpirationDate'] as String?,
      lots: (json['lots'] as List? ?? [])
          .map((l) => LotDetail.fromJson(l as Map<String, dynamic>))
          .toList(),
    );
  }
}

class LotDetail {
  final String inventoryItemId;
  final double quantity;
  final String? expirationDate;
  final String? alertDate;
  final String? locationId;
  final String? locationName; // Añadido para visualización
  final int? daysUntilExpiration;
  final String status;

  LotDetail({
    required this.inventoryItemId,
    required this.quantity,
    this.expirationDate,
    this.alertDate,
    this.locationId,
    this.locationName,
    this.daysUntilExpiration,
    required this.status,
  });

  LotDetail copyWith({
    String? inventoryItemId,
    double? quantity,
    String? expirationDate,
    String? alertDate,
    String? locationId,
    String? locationName,
    int? daysUntilExpiration,
    String? status,
  }) {
    return LotDetail(
      inventoryItemId: inventoryItemId ?? this.inventoryItemId,
      quantity: quantity ?? this.quantity,
      expirationDate: expirationDate ?? this.expirationDate,
      alertDate: alertDate ?? this.alertDate,
      locationId: locationId ?? this.locationId,
      locationName: locationName ?? this.locationName,
      daysUntilExpiration: daysUntilExpiration ?? this.daysUntilExpiration,
      status: status ?? this.status,
    );
  }

  factory LotDetail.fromJson(Map<String, dynamic> json) {
    return LotDetail(
      inventoryItemId: json['inventoryItemId'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      expirationDate: json['expirationDate'] as String?,
      alertDate: json['alertDate'] as String?,
      locationId: json['locationId'] as String?,
      locationName: json['locationName'] as String? ?? json['location'] as String?,
      daysUntilExpiration: json['daysUntilExpiration'] as int?,
      status: json['status'] as String? ?? 'ACTIVE',
    );
  }
}
