import '../database/database_helper.dart';
import '../models/sala.dart';

class SalaRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<int> inserir(Sala sala) async {
    final db = await _db.database;

    return await db.insert('sala', sala.toMap());
  }

  Future<List<Sala>> listar() async {
    final db = await _db.database;

    final resultado = await db.query('sala');

    return resultado.map((e) => Sala.fromMap(e)).toList();
  }

  Future<int> atualizar(Sala sala) async {
    final db = await _db.database;

    return await db.update(
      'sala',
      sala.toMap(),
      where: 'id = ?',
      whereArgs: [sala.id],
    );
  }

  Future<int> excluir(int id) async {
    final db = await _db.database;

    return await db.delete('sala', where: 'id = ?', whereArgs: [id]);
  }
}
