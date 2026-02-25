class Medicine {
  final int medicineId;
  final String name;
  final String description;
  final DateTime expiryDate;
  final int quantity;
  final String unit;
  final String lotNo;
  final String storageLocation;
  final int? manufacturerId;
  final int? supplierId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? sku;
  final String? barcode;


  Medicine({
    required this.medicineId,
    required this.name,
    required this.description,
    required this.expiryDate,
    required this.quantity,
    required this.unit,
    required this.lotNo,
    required this.storageLocation,
    this.manufacturerId,
    this.supplierId,
    required this.createdAt,
    required this.updatedAt,
    this.sku,
    this.barcode,

  });

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
    medicineId: json['medicine_id'],
    name: json['name'],
    description: json['description'] ?? '',
    expiryDate: DateTime.parse(json['expiry_date']),
    quantity: json['quantity'],
    unit: json['unit'] ?? '',
    lotNo: json['lot_no'] ?? '',
    storageLocation: json['storage_location'] ?? '',
    manufacturerId: json['manufacturer_id'],
    supplierId: json['supplier_id'],
    createdAt: DateTime.parse(json['created_at']),
    updatedAt: DateTime.parse(json['updated_at']),
    sku: json['sku'],
    barcode: json['barcode'],

  );

  Map<String, dynamic> toJson() => {
    'medicine_id': medicineId,
    'name': name,
    'description': description,
    'expiry_date': expiryDate.toIso8601String(),
    'quantity': quantity,
    'unit': unit,
    'lot_no': lotNo,
    'storage_location': storageLocation,
    'manufacturer_id': manufacturerId,
    'supplier_id': supplierId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'sku': sku,
    'barcode': barcode,
  };
}
