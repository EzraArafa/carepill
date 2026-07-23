class Medicine {
  final String? id;
  final String name;
  final String dosage;
  final int stock;

  Medicine({
    this.id,
    required this.name,
    required this.dosage,
    required this.stock,
  });

  // Konversi dari Map (SQLite) ke Object Medicine
  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      id: map['id'],
      name: map['name'],
      dosage: map['dosage'],
      stock: map['stock'],
    );
  }

  // Konversi dari Object Medicine ke Map (SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'stock': stock,
    };
  }
}