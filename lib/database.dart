// required package imports
import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:todo/dao/subtache_dao.dart';
import 'package:todo/entity/subtache.dart';

import 'dao/tache_dao.dart';
import 'entity/tache.dart';

part 'database.g.dart'; // the generated code will be there

// Migration from version 1 to 2: ensure Subtache table exists for old installs
final migration1to2 = Migration(1, 2, (db) async {
  await db.execute(
    'CREATE TABLE IF NOT EXISTS `Subtache` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `idTache` INTEGER NOT NULL, `nom` TEXT NOT NULL, `statut` INTEGER NOT NULL, FOREIGN KEY(`idTache`) REFERENCES `Tache`(`id`) ON DELETE CASCADE)');
});

// Adds user scoping on tasks
final migration2to3 = Migration(2, 3, (db) async {
  await db.execute(
    'ALTER TABLE Tache ADD COLUMN userName TEXT NOT NULL DEFAULT ""');
});


@Database(version: 3, entities: [Tache,Subtache])
abstract class AppDatabase extends FloorDatabase {
  TacheDao get tacheDao;
  SubtacheDao get subtacheDao;
}
