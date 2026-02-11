class User {
  final int? id;
  final String nis;
  final String nama;
  final String username;
  final String password;
  final int isAdmin;

  User({
    this.id,
    required this.nis,
    required this.nama,
    required this.username,
    required this.password,
    required this.isAdmin,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      nis: map['nis']?.toString() ?? '',
      nama: map['nama']?.toString() ?? '',
      username: map['username'].toString(),
      password: map['password'].toString(),
      isAdmin: map['is_admin'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nis': nis,
      'nama': nama,
      'username': username,
      'password': password,
      'is_admin': isAdmin,
    };
  }
}
