class Applicant() {
  int id = 0;
  String name = '';
  String email = '';
  String? storageId;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'email': email};

  factory Applicant.fromJson(Map<String, dynamic> json) => Applicant()
    ..id = json['id'] as int? ?? 0
    ..name = json['name'] as String? ?? ''
    ..email = json['email'] as String? ?? '';
}