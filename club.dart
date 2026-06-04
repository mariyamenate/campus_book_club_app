class Club {
  final String id;
  final String name;
  final String? description;
  final String? createdBy;

  Club({required this.id, required this.name, this.description, this.createdBy});

  factory Club.fromMap(Map<String, dynamic> map) => Club(
    id: map['id'], name: map['name'], description: map['description'], createdBy: map['created_by'],
  );
}
