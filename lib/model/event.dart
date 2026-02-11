class Event {
  final int? id;
  final String judul;
  final String deskripsi;
  final String tanggal;

  Event({
    this.id,
    required this.judul,
    required this.deskripsi,
    required this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'deskripsi': deskripsi,
      'tanggal': tanggal,
    };
  }

  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id'],
      judul: map['judul'],
      deskripsi: map['deskripsi'],
      tanggal: map['tanggal'],
    );
  }
}
