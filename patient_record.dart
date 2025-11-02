/// 患者记录模型
class PatientRecord {
  final String id;
  final String name;
  final String gender;
  final int age;
  final String imagePath;
  final DateTime createTime;
  final String? notes;

  PatientRecord({
    required this.id,
    required this.name,
    required this.gender,
    required this.age,
    required this.imagePath,
    required this.createTime,
    this.notes,
  });

  // 转换为 Map（用于数据库存储）
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'gender': gender,
      'age': age,
      'imagePath': imagePath,
      'createTime': createTime.millisecondsSinceEpoch,
      'notes': notes,
    };
  }

  // 从 Map 创建对象
  factory PatientRecord.fromMap(Map<String, dynamic> map) {
    return PatientRecord(
      id: map['id'] as String,
      name: map['name'] as String,
      gender: map['gender'] as String,
      age: map['age'] as int,
      imagePath: map['imagePath'] as String,
      createTime: DateTime.fromMillisecondsSinceEpoch(map['createTime'] as int),
      notes: map['notes'] as String?,
    );
  }

  // 复制对象（用于编辑）
  PatientRecord copyWith({
    String? id,
    String? name,
    String? gender,
    int? age,
    String? imagePath,
    DateTime? createTime,
    String? notes,
  }) {
    return PatientRecord(
      id: id ?? this.id,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      imagePath: imagePath ?? this.imagePath,
      createTime: createTime ?? this.createTime,
      notes: notes ?? this.notes,
    );
  }
}
