class Agendamento {
  final int? id;

  final int salaId;

  final DateTime dataHoraInicio;

  final DateTime dataHoraFim;

  Agendamento({
    this.id,
    required this.salaId,
    required this.dataHoraInicio,
    required this.dataHoraFim,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sala_id': salaId,
      'data_hora_inicio': dataHoraInicio.toIso8601String(),
      'data_hora_fim': dataHoraFim.toIso8601String(),
    };
  }

  factory Agendamento.fromMap(Map<String, dynamic> map) {
    return Agendamento(
      id: map['id'],
      salaId: map['sala_id'],
      dataHoraInicio: DateTime.parse(map['data_hora_inicio']),
      dataHoraFim: DateTime.parse(map['data_hora_fim']),
    );
  }
}
