import 'package:intl/intl.dart';

class Tache {
  int id;
  String nom;
  bool statut;
  DateTime startDate;
  DateTime endDate;
  String description;
  List<SubTask> subTasks;

  static final dateFormatter = DateFormat('dd/MM/yyyy');
  static final dateFormatt = DateFormat('dd/MM/yyyy');
  static final timeFormatter = DateFormat('HH:mm');
  static final timeFormatt = DateFormat('HH:mm');

  Tache(
    this.id,
    this.nom,
    this.statut,
    this.startDate,
    this.endDate,
    this.description, {
    List<SubTask>? subTasks,
  }) : subTasks = subTasks ?? [];

  String get dateFormatted => dateFormatter.format(startDate);
  String get timeFormatted => timeFormatter.format(startDate);

  String get dateFormatte => dateFormatt.format(endDate);
  String get timeFormatte => timeFormatt.format(endDate);

  factory Tache.fromJson(Map json) {
    return Tache(
      json["id"],
      json["nom"],
      json["statut"],
      json["startDate"],
      json["endDate"],
      json["description"],
      subTasks: (json['subTasks'] as List<dynamic>? ?? [])
          .map((item) => SubTask.fromJson(item))
          .toList(),
    );
  }
}

class SubTask {
  String title;
  bool completed;

  SubTask({
    required this.title,
    this.completed = false,
  });

  factory SubTask.fromJson(Map json) {
    return SubTask(
      title: json['title'] ?? '',
      completed: json['completed'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'completed': completed,
    };
  }
}
