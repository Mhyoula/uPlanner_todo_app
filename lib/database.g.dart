// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $AppDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $AppDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<AppDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder implements $AppDatabaseBuilderContract {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $AppDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<AppDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$AppDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$AppDatabase extends AppDatabase {
  _$AppDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  TacheDao? _tacheDaoInstance;

  SubtacheDao? _subtacheDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 3,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `Tache` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `userName` TEXT NOT NULL, `nom` TEXT NOT NULL, `statut` INTEGER NOT NULL, `startDate` TEXT NOT NULL, `endDate` TEXT NOT NULL, `description` TEXT NOT NULL)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `Subtache` (`id` INTEGER, `idTache` INTEGER, `nom` TEXT NOT NULL, `statut` INTEGER NOT NULL, PRIMARY KEY (`id`))');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  TacheDao get tacheDao {
    return _tacheDaoInstance ??= _$TacheDao(database, changeListener);
  }

  @override
  SubtacheDao get subtacheDao {
    return _subtacheDaoInstance ??= _$SubtacheDao(database, changeListener);
  }
}

class _$TacheDao extends TacheDao {
  _$TacheDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database, changeListener),
        _tacheInsertionAdapter = InsertionAdapter(
            database,
            'Tache',
            (Tache item) => <String, Object?>{
                  'id': item.id,
                  'userName': item.userName,
                  'nom': item.nom,
                  'statut': item.statut ? 1 : 0,
                  'startDate': item.startDate,
                  'endDate': item.endDate,
                  'description': item.description
                },
            changeListener),
        _tacheUpdateAdapter = UpdateAdapter(
            database,
            'Tache',
            ['id'],
            (Tache item) => <String, Object?>{
                  'id': item.id,
                  'userName': item.userName,
                  'nom': item.nom,
                  'statut': item.statut ? 1 : 0,
                  'startDate': item.startDate,
                  'endDate': item.endDate,
                  'description': item.description
                },
            changeListener),
        _tacheDeletionAdapter = DeletionAdapter(
            database,
            'Tache',
            ['id'],
            (Tache item) => <String, Object?>{
                  'id': item.id,
                  'userName': item.userName,
                  'nom': item.nom,
                  'statut': item.statut ? 1 : 0,
                  'startDate': item.startDate,
                  'endDate': item.endDate,
                  'description': item.description
                },
            changeListener);

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<Tache> _tacheInsertionAdapter;

  final UpdateAdapter<Tache> _tacheUpdateAdapter;

  final DeletionAdapter<Tache> _tacheDeletionAdapter;

  @override
  Future<List<Tache>> findAlltask(String userName) async {
    return _queryAdapter.queryList('SELECT * FROM Tache WHERE userName = ?1',
        mapper: (Map<String, Object?> row) => Tache(
            row['id'] as int?,
            row['userName'] as String,
            row['nom'] as String,
            (row['statut'] as int) != 0,
            row['startDate'] as String,
            row['endDate'] as String,
            row['description'] as String),
        arguments: [userName]);
  }

  @override
  Stream<List<Tache>?> findAlltache(String userName) {
    return _queryAdapter.queryListStream(
        'SELECT * FROM Tache WHERE userName = ?1',
        mapper: (Map<String, Object?> row) => Tache(
            row['id'] as int?,
            row['userName'] as String,
            row['nom'] as String,
            (row['statut'] as int) != 0,
            row['startDate'] as String,
            row['endDate'] as String,
            row['description'] as String),
        arguments: [userName],
        queryableName: 'Tache',
        isView: false);
  }

  @override
  Stream<List<String>> findAllTaskName(String userName) {
    return _queryAdapter.queryListStream(
        'SELECT nom FROM Tache WHERE userName = ?1',
        mapper: (Map<String, Object?> row) => row.values.first as String,
        arguments: [userName],
        queryableName: 'Tache',
        isView: false);
  }

  @override
  Stream<Tache?> findTaskById(
    int id,
    String userName,
  ) {
    return _queryAdapter.queryStream(
        'SELECT * FROM Tache WHERE id = ?1 AND userName = ?2',
        mapper: (Map<String, Object?> row) => Tache(
            row['id'] as int?,
            row['userName'] as String,
            row['nom'] as String,
            (row['statut'] as int) != 0,
            row['startDate'] as String,
            row['endDate'] as String,
            row['description'] as String),
        arguments: [id, userName],
        queryableName: 'Tache',
        isView: false);
  }

  @override
  Stream<int?> countToday(
    String today,
    String userName,
  ) {
    return _queryAdapter.queryStream(
        'SELECT COUNT(*) FROM Tache WHERE date(startDate) = date(?1) AND statut = 0 AND userName = ?2',
        mapper: (Map<String, Object?> row) => row.values.first as int,
        arguments: [today, userName],
        queryableName: 'Tache',
        isView: false);
  }

  @override
  Stream<int?> countScheduled(
    String today,
    String userName,
  ) {
    return _queryAdapter.queryStream(
        'SELECT COUNT(*) FROM Tache WHERE date(startDate) > date(?1) AND statut = 0 AND userName = ?2',
        mapper: (Map<String, Object?> row) => row.values.first as int,
        arguments: [today, userName],
        queryableName: 'Tache',
        isView: false);
  }

  @override
  Stream<int?> countOverdue(
    String now,
    String userName,
  ) {
    return _queryAdapter.queryStream(
        'SELECT COUNT(*) FROM Tache WHERE datetime(COALESCE(endDate, startDate)) < datetime(?1) AND statut = 0 AND userName = ?2',
        mapper: (Map<String, Object?> row) => row.values.first as int,
        arguments: [now, userName],
        queryableName: 'Tache',
        isView: false);
  }

  @override
  Stream<int?> countAll(String userName) {
    return _queryAdapter.queryStream(
        'SELECT COUNT(*) FROM Tache WHERE statut = 0 AND userName = ?1',
        mapper: (Map<String, Object?> row) => row.values.first as int,
        arguments: [userName],
        queryableName: 'Tache',
        isView: false);
  }

  @override
  Future<void> createTache(Tache tache) async {
    await _tacheInsertionAdapter.insert(tache, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateTache(Tache tache) async {
    await _tacheUpdateAdapter.update(tache, OnConflictStrategy.replace);
  }

  @override
  Future<void> updateStatut(Tache tache) async {
    await _tacheUpdateAdapter.update(tache, OnConflictStrategy.abort);
  }

  @override
  Future<void> deleteTache(Tache tache) async {
    await _tacheDeletionAdapter.delete(tache);
  }
}

class _$SubtacheDao extends SubtacheDao {
  _$SubtacheDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database, changeListener),
        _subtacheInsertionAdapter = InsertionAdapter(
            database,
            'Subtache',
            (Subtache item) => <String, Object?>{
                  'id': item.id,
                  'idTache': item.idTache,
                  'nom': item.nom,
                  'statut': item.statut ? 1 : 0
                },
            changeListener),
        _subtacheUpdateAdapter = UpdateAdapter(
            database,
            'Subtache',
            ['id'],
            (Subtache item) => <String, Object?>{
                  'id': item.id,
                  'idTache': item.idTache,
                  'nom': item.nom,
                  'statut': item.statut ? 1 : 0
                },
            changeListener),
        _subtacheDeletionAdapter = DeletionAdapter(
            database,
            'Subtache',
            ['id'],
            (Subtache item) => <String, Object?>{
                  'id': item.id,
                  'idTache': item.idTache,
                  'nom': item.nom,
                  'statut': item.statut ? 1 : 0
                },
            changeListener);

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<Subtache> _subtacheInsertionAdapter;

  final UpdateAdapter<Subtache> _subtacheUpdateAdapter;

  final DeletionAdapter<Subtache> _subtacheDeletionAdapter;

  @override
  Stream<List<Subtache>> findChildByParent(int id) {
    return _queryAdapter.queryListStream(
        'SELECT * FROM Subtache WHERE idTache = ?1',
        mapper: (Map<String, Object?> row) => Subtache(
            row['id'] as int?,
            row['idTache'] as int?,
            row['nom'] as String,
            (row['statut'] as int) != 0),
        arguments: [id],
        queryableName: 'Subtache',
        isView: false);
  }

  @override
  Future<void> addSubtask(Subtache subtache) async {
    await _subtacheInsertionAdapter.insert(subtache, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateStatut(Subtache subtache) async {
    await _subtacheUpdateAdapter.update(subtache, OnConflictStrategy.abort);
  }

  @override
  Future<void> updateSubtask(Subtache subtache) async {
    await _subtacheUpdateAdapter.update(subtache, OnConflictStrategy.abort);
  }

  @override
  Future<void> deleteSubtask(Subtache subtache) async {
    await _subtacheDeletionAdapter.delete(subtache);
  }
}
