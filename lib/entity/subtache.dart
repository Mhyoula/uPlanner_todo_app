import 'package:floor/floor.dart';


@entity
class Subtache {
  @primaryKey
  
  final int? id;
  final int? idTache;
  final String nom;
  final bool statut;
  

  
  Subtache(this.id,this.idTache, this.nom,this.statut);
}