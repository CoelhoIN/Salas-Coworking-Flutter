class Sala {
  final int? id;
  final String nome;

  Sala({this.id, required this.nome});

  Map<String, dynamic> toMap() {
    return {'id': id, 'nome': nome};
  }

  factory Sala.fromMap(Map<String, dynamic> map) {
    return Sala(id: map['id'], nome: map['nome']);
  }
}
