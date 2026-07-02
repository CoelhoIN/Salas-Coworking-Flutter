import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('coworking.db');

    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();

    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''

      CREATE TABLE sala (

        id INTEGER PRIMARY KEY AUTOINCREMENT,

        nome TEXT NOT NULL COLLATE NOCASE UNIQUE

      );

    ''');

    await db.execute('''

      CREATE TABLE agendamento (

        id INTEGER PRIMARY KEY AUTOINCREMENT,

        sala_id INTEGER NOT NULL,

        data_hora_inicio TEXT NOT NULL,

        data_hora_fim TEXT NOT NULL,


        FOREIGN KEY(sala_id)

        REFERENCES sala(id)

        ON DELETE RESTRICT,


        CHECK(
          data_hora_fim > data_hora_inicio
        )

      );

    ''');

    await db.execute('''

      CREATE TABLE log_operacao (

        id INTEGER PRIMARY KEY AUTOINCREMENT,

        tabela TEXT NOT NULL,

        operacao TEXT NOT NULL,

        data_hora TEXT NOT NULL

        DEFAULT CURRENT_TIMESTAMP

      );

    ''');

    await _createTriggers(db);
  }

  Future<void> _createTriggers(Database db) async {
    // ======================================
    // IMPEDIR SOBREPOSIÇÃO - INSERT
    // ======================================

    await db.execute('''

    CREATE TRIGGER validar_sobreposicao_insert

    BEFORE INSERT ON agendamento

    BEGIN


      SELECT RAISE(
        ABORT,
        'Já existe um agendamento para essa sala neste período.'
      )


      WHERE EXISTS (


        SELECT 1

        FROM agendamento


        WHERE sala_id = NEW.sala_id


        AND NEW.data_hora_inicio < data_hora_fim


        AND NEW.data_hora_fim > data_hora_inicio


      );


    END;

    ''');

    // ======================================
    // IMPEDIR SOBREPOSIÇÃO - UPDATE
    // ======================================

    await db.execute('''

    CREATE TRIGGER validar_sobreposicao_update

    BEFORE UPDATE ON agendamento

    BEGIN


      SELECT RAISE(
        ABORT,
        'Já existe um agendamento para essa sala neste período.'
      )


      WHERE EXISTS (


        SELECT 1

        FROM agendamento


        WHERE sala_id = NEW.sala_id


        AND id <> NEW.id


        AND NEW.data_hora_inicio < data_hora_fim


        AND NEW.data_hora_fim > data_hora_inicio


      );


    END;

    ''');

    // ======================================
    // BLOQUEAR EXCLUSÃO DE SALA FUTURA
    // ======================================

    await db.execute('''

    CREATE TRIGGER bloquear_exclusao_sala


    BEFORE DELETE ON sala


    BEGIN


      SELECT RAISE(
        ABORT,
        'Não é possível excluir sala com agendamento futuro.'
      )


      WHERE EXISTS (


        SELECT 1

        FROM agendamento


        WHERE sala_id = OLD.id


        AND datetime(replace(data_hora_fim, 'T', ' ')) > datetime('now', 'localtime')


      );


    END;

    ''');

    // ======================================
    // LOG SALA
    // ======================================

    await db.execute('''

    CREATE TRIGGER log_insert_sala


    AFTER INSERT ON sala


    BEGIN


      INSERT INTO log_operacao
      (
        tabela,
        operacao
      )

      VALUES
      (
        'sala',
        'INSERT'
      );


    END;

    ''');

    await db.execute('''

    CREATE TRIGGER log_update_sala


    AFTER UPDATE ON sala


    BEGIN


      INSERT INTO log_operacao
      (
        tabela,
        operacao
      )

      VALUES
      (
        'sala',
        'UPDATE'
      );


    END;

    ''');

    await db.execute('''

    CREATE TRIGGER log_delete_sala


    AFTER DELETE ON sala


    BEGIN


      INSERT INTO log_operacao
      (
        tabela,
        operacao
      )

      VALUES
      (
        'sala',
        'DELETE'
      );


    END;

    ''');

    // ======================================
    // LOG AGENDAMENTO
    // ======================================

    await db.execute('''

    CREATE TRIGGER log_insert_agendamento


    AFTER INSERT ON agendamento


    BEGIN


      INSERT INTO log_operacao
      (
        tabela,
        operacao
      )

      VALUES
      (
        'agendamento',
        'INSERT'
      );


    END;

    ''');

    await db.execute('''

    CREATE TRIGGER log_update_agendamento


    AFTER UPDATE ON agendamento


    BEGIN


      INSERT INTO log_operacao
      (
        tabela,
        operacao
      )

      VALUES
      (
        'agendamento',
        'UPDATE'
      );


    END;

    ''');

    await db.execute('''

    CREATE TRIGGER log_delete_agendamento


    AFTER DELETE ON agendamento


    BEGIN


      INSERT INTO log_operacao
      (
        tabela,
        operacao
      )

      VALUES
      (
        'agendamento',
        'DELETE'
      );


    END;

    ''');
  }
}
