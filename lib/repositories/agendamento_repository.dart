import '../database/database_helper.dart';
import '../models/agendamento.dart';

class AgendamentoRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<int> inserir(Agendamento agendamento) async {
    final db = await _db.database;
    return await db.insert('agendamento', agendamento.toMap());
  }

  Future<List<Agendamento>> listar() async {
    final db = await _db.database;

    final resultado = await db.query('agendamento');

    return resultado.map((e) => Agendamento.fromMap(e)).toList();
  }

  Future<int> atualizar(Agendamento agendamento) async {
    final db = await _db.database;

    return await db.update(
      'agendamento',

      agendamento.toMap(),

      where: 'id = ?',

      whereArgs: [agendamento.id],
    );
  }

  Future<int> excluir(int id) async {
    final db = await _db.database;

    return await db.delete('agendamento', where: 'id = ?', whereArgs: [id]);
  }
}
