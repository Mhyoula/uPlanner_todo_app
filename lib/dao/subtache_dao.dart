import 'package:floor/floor.dart';
import 'package:todo/entity/subtache.dart';

@dao
abstract class SubtacheDao {
  @Query('SELECT * FROM Subtache WHERE idTache = :id')
  Stream<List<Subtache>> findChildByParent(int id);

  
  @insert
  Future<void> addSubtask(Subtache subtache);

  @update
  Future<void> updateStatut(Subtache subtache);

  @update
  Future<void> updateSubtask(Subtache subtache);

  @delete
  Future<void> deleteSubtask(Subtache subtache);
}