import 'package:todo/database.dart';
AppDatabase? database;
Future<void> initDb() async {
  database = await $FloorAppDatabase
      .databaseBuilder('todotachv4.db')
      .addMigrations([migration1to2, migration2to3])
      .build();
}
