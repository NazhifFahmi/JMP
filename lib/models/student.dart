class Student {
  final int? id;
  final String nim; // Nomor Induk Mahasiswa
  final String name;
  final DateTime birthDate; // Tanggal lahir
  final String gender; // Jenis kelamin
  final String address; // Alamat
  final DateTime createdAt;

  Student({
    this.id,
    required this.nim,
    required this.name,
    required this.birthDate,
    required this.gender,
    required this.address,
    required this.createdAt,
  });

  // Convert Student to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nim': nim,
      'name': name,
      'birthDate': birthDate.millisecondsSinceEpoch,
      'gender': gender,
      'address': address,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  // Create Student from Map
  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'],
      nim: map['nim'],
      name: map['name'],
      birthDate: DateTime.fromMillisecondsSinceEpoch(map['birthDate']),
      gender: map['gender'],
      address: map['address'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
    );
  }

  // Create a copy with modified fields
  Student copyWith({
    int? id,
    String? nim,
    String? name,
    DateTime? birthDate,
    String? gender,
    String? address,
    DateTime? createdAt,
  }) {
    return Student(
      id: id ?? this.id,
      nim: nim ?? this.nim,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Student{id: $id, nim: $nim, name: $name, birthDate: $birthDate, gender: $gender, address: $address, createdAt: $createdAt}';
  }
}
