import 'package:floor/floor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';

@entity
class Tache {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final String userName;
  final String nom;
  final bool statut;
  final String startDate;
  final String endDate;
  final String description;

  static final dateFormatter = DateFormat('dd/MM/yyyy');
  static final dateFormatt = DateFormat('dd/MM/yyyy');
  static final timeFormatter = DateFormat('HH:mm');
  static final timeFormatt = DateFormat('HH:mm');

  Tache(
    this.id,
    this.userName,
    this.nom,
    this.statut,
    this.startDate,
    this.endDate,
    this.description,
  );

  DateTime? get startDateParsed => DateTime.tryParse(startDate);
  DateTime? get endDateParsed => DateTime.tryParse(endDate);

  String get dateFormatted => dateFormatter.format(startDateParsed!);
  String get timeFormatted => timeFormatter.format(startDateParsed!);

  String get dateFormatte => dateFormatt.format(endDateParsed!);
  String get timeFormatte => timeFormatt.format(endDateParsed!);
}
