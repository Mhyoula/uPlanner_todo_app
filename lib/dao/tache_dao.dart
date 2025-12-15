import 'package:floor/floor.dart';
import 'package:todo/entity/tache.dart';


@dao
abstract class TacheDao {
  @Query('SELECT * FROM Tache WHERE userName = :userName')
  Future<List<Tache>> findAlltask(String userName);

  @Query('SELECT * FROM Tache WHERE userName = :userName')
  Stream<List<Tache>?> findAlltache(String userName);

  @Query('SELECT nom FROM Tache WHERE userName = :userName')
  Stream<List<String>> findAllTaskName(String userName);

  @Query('SELECT * FROM Tache WHERE id = :id AND userName = :userName')
  Stream<Tache?> findTaskById(int id, String userName);
  
  @Query(
    'SELECT COUNT(*) FROM Tache WHERE date(startDate) = date(:today) AND statut = 0 AND userName = :userName',
  )
  Stream<int?> countToday(String today, String userName);

  @Query(
    'SELECT COUNT(*) FROM Tache WHERE date(startDate) > date(:today) AND statut = 0 AND userName = :userName',
  )
  Stream<int?> countScheduled(String today, String userName);

  @Query(
    'SELECT COUNT(*) FROM Tache WHERE datetime(COALESCE(endDate, startDate)) < datetime(:now) AND statut = 0 AND userName = :userName',
  )
  Stream<int?> countOverdue(String now, String userName);

  @Query('SELECT COUNT(*) FROM Tache WHERE statut = 0 AND userName = :userName')
  Stream<int?> countAll(String userName);


  @insert
  Future<void> createTache(Tache tache);
  
  @Update(onConflict: OnConflictStrategy.replace)
  Future<void> updateTache(Tache tache);

  @update
  Future<void> updateStatut(Tache tache);

   @delete
  Future<void> deleteTache(Tache tache);

}
