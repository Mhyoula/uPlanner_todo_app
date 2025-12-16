import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import 'package:get/get.dart';

import 'package:todo/database.dart';

import 'package:intl/intl.dart';
import 'package:todo/database/data.dart';
import 'package:todo/entity/tache.dart';
import 'package:todo/entity/subtache.dart';
import 'package:todo/screens/login_page.dart';
import 'package:todo/screens/profile_user.dart';
import 'package:todo/screens/setting_app.dart';
import 'package:todo/services/session.dart';
import 'package:todo/widgets/uplanner_logo.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  const HomeScreen({super.key, required this.userName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int? _expandedTaskId;
  final TextEditingController _searchController = TextEditingController();
  DateTime _nowSnapshot = DateTime.now();
  Timer? _nowTimer;
  String _searchQuery = '';
  String _activeFilter = 'today';
  String ?_displayName;
  String get _filterTitle {
    switch (_activeFilter) {
      case 'scheduled':
        return "Tâches prévues";
      case 'overdue':
        return "Tâches en retard";
      case 'done':
        return "Tâches terminées";
      case 'all':
        return "Toutes les tâches";
      case 'today':
      default:
        return "Tâches du jour";
    }
  }

  String get _initial {
    final trimmed = (_displayName ?? widget.userName).trim();
    return trimmed.isNotEmpty ? trimmed[0].toUpperCase() : '?';
  }

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this);
    _displayName = widget.userName;
    _nowSnapshot = DateTime.now();
    _nowTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {
        _nowSnapshot = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    _nowTimer?.cancel();
    super.dispose();
  }

  Future<void> _openProfile() async {
    final email = await Session.loadEmail() ?? 'Non renseigné';
    final result = await Get.to<Map<String, String>?>(
      () => ProfileUser(
        userName: _displayName ?? widget.userName,
        email: email,
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _displayName = result['name'] ?? _displayName;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final media = MediaQuery.of(context);
    final bottomPadding = media.padding.bottom;
    final appBarHeight = media.padding.top + 120;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        toolbarHeight: appBarHeight,
        flexibleSpace: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(16, media.padding.top + 8, 16, 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? const [Color(0xFF121212), Color(0xFF1E1E1E)]
                  : const [Colors.white, Colors.white],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: _openProfile,
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor:
                          const Color(0xFF3B82F6).withOpacity(0.18),
                      child: Text(
                        _initial,
                        style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF1C1F30),
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Bonjour !",
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black54,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                         _displayName ?? widget.userName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Stack(
                    children: [
                      IconButton(
                        onPressed: () async {
                          await Session.clearUser();
                          Get.offAll(() => const LoginPage());
                        },
                        icon: Icon(
                          Icons.logout,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              RichText(
                text: TextSpan(
                  text: "Vous avez des tâches",
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Restons concentrés et terminons-les",
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: BottomAppBar(
        shape: null,
        notchMargin: 0,
        elevation: 8,
        color: isDark ? const Color(0xFF141624) : Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: Icon(
                  Icons.home_outlined,
                  color: isDark ? Colors.white : const Color(0xFF3B82F6),
                ),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(
                  Icons.list_alt_outlined,
                  color: isDark ? Colors.white70 : const Color(0xFF64748B),
                ),
                onPressed: () => _showTaskListSheet(context, widget.userName),
              ),
              GestureDetector(
                onTap: () => createTache(),
                child: SizedBox(
                  height: 46,
                  width: 46,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFF4F8CFF), Color(0xFF2E6EF2)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(Icons.add, color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.person,
                  color: isDark ? Colors.white70 : const Color(0xFF64748B),
                ),
                onPressed: _openProfile,
              ),
              IconButton(
                icon: Icon(
                  Icons.settings,
                  color: isDark ? Colors.white70 : const Color(0xFF64748B),
                ),
                onPressed: () => Get.to(() => const SettingApp()),
              ),
            ],
          ),
        ),
      ),
      body: StreamBuilder<List<Tache>?>(
        stream:
            database?.tacheDao.findAlltache(widget.userName) ??
            const Stream<List<Tache>?>.empty(),
        initialData: const <Tache>[],
        builder: (context, snapshot) {
          final data = snapshot.data;
          if (data == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final now = _nowSnapshot;
          final today = DateFormat('yyyy-MM-dd').format(now);
          final todayDay = now;
          final todayDateOnly = DateTime(
            todayDay.year,
            todayDay.month,
            todayDay.day,
          );

          final List<Tache> tasks = (data as List?)?.cast<Tache>() ?? [];
          final String query = _searchQuery.trim().toLowerCase();
          final List<Tache> activeTasks = tasks
              .where((t) => t.statut == false)
              .toList();

          final List<Tache> todayTasks = activeTasks.where((t) {
            final d = t.startDateParsed;
            if (d == null) return false;
            final dateOnly = DateTime(d.year, d.month, d.day);
            return dateOnly == todayDateOnly;
          }).toList();

          final List<Tache> scheduledTasks = activeTasks.where((t) {
            final d = t.startDateParsed;
            if (d == null) return false;
            final dateOnly = DateTime(d.year, d.month, d.day);
            return d.isAfter(now) && dateOnly != todayDateOnly;
          }).toList();

          final List<Tache> overdueTasks =
              activeTasks.where((t) => _isTaskOverdue(t, now)).toList();
          final List<Tache> completedTasks = tasks
              .where((t) => t.statut == true)
              .toList();

          List<Tache> baseTasks;
          switch (_activeFilter) {
            case 'scheduled':
              baseTasks = scheduledTasks;
              break;
            case 'overdue':
              baseTasks = overdueTasks;
              break;
            case 'done':
              baseTasks = completedTasks;
              break;
            case 'all':
              baseTasks = activeTasks;
              break;
            case 'today':
            default:
              baseTasks = todayTasks;
              break;
          }

          final List<Tache> filteredTasks = query.isEmpty
              ? baseTasks
              : baseTasks
                    .where(
                      (t) =>
                          t.nom.toLowerCase().contains(query) ||
                          t.description.toLowerCase().contains(query),
                    )
                    .toList();
          final boxWidth = (MediaQuery.of(context).size.width - 44) / 2;

          return SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: bottomPadding + 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        StreamBuilder<int?>(
                          stream: database?.tacheDao.countToday(
                            today,
                            widget.userName,
                          ),
                          initialData: 0,
                          builder: (context, snap) {
                            final isSelected = _activeFilter == 'today';
                            return createBox(
                              color: const Color(0xFF4F8CFF),
                              title: "Aujourd'hui",
                              value: (snap.data ?? 0).toString(),
                              icon: Icons.access_time,
                              width: boxWidth,
                              selected: isSelected,
                              isDark: isDark,
                              onTap: () =>
                                  setState(() => _activeFilter = 'today'),
                            );
                          },
                        ),
                        StreamBuilder<int?>(
                          stream: database?.tacheDao.countScheduled(
                            today,
                            widget.userName,
                          ),
                          initialData: 0,
                          builder: (context, snap) {
                            final isSelected = _activeFilter == 'scheduled';
                            return createBox(
                              color: const Color(0xFF9CA3AF),
                              title: "Prévues",
                              value: (snap.data ?? 0).toString(),
                              icon: Icons.schedule_outlined,
                              width: boxWidth,
                              selected: isSelected,
                              isDark: isDark,
                              onTap: () =>
                                  setState(() => _activeFilter = 'scheduled'),
                            );
                          },
                        ),
                        StreamBuilder(
                          stream: database?.tacheDao.countAll(widget.userName),
                          builder: (context, snap) {
                            final isSelected = _activeFilter == 'all';
                            return createBox(
                              color: const Color(0xFF34D399),
                              title: "Toutes",
                              value: (snap.data ?? 0).toString(),
                              icon: Icons.list_alt_outlined,
                              width: boxWidth,
                              selected: isSelected,
                              isDark: isDark,
                              onTap: () =>
                                  setState(() => _activeFilter = 'all'),
                            );
                          },
                        ),
                        Builder(
                          builder: (context) {
                            final isSelected = _activeFilter == 'done';
                            return createBox(
                              color: const Color(0xFF22C55E),
                              title: "Terminées",
                              value: completedTasks.length.toString(),
                              icon: Icons.check_circle_outline,
                              width: boxWidth,
                              selected: isSelected,
                              isDark: isDark,
                              onTap: () =>
                                  setState(() => _activeFilter = 'done'),
                            );
                          },
                        ),
                        Builder(
                          builder: (context) {
                            final isSelected = _activeFilter == 'overdue';
                            return createBox(
                              color: const Color(0xFFF97316),
                              title: "En retard",
                              value: overdueTasks.length.toString(),
                              icon: Icons.av_timer_outlined,
                              width: boxWidth,
                              selected: isSelected,
                              isDark: isDark,
                              onTap: () =>
                                  setState(() => _activeFilter = 'overdue'),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _filterTitle,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  if (filteredTasks.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          "Aucune tâche",
                          style: TextStyle(
                            color: isDark ? Colors.white54 : Colors.black54,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredTasks.length,
                      itemBuilder: (context, i) => _buildDismissibleTask(
                        filteredTasks[i],
                        now,
                        isDark,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget createBox({
    required Color color,
    required String title,
    required String value,
    required IconData icon,
    double width = 140,
    bool selected = false,
    VoidCallback? onTap,
    bool isDark = false,
  }) {
    bool isHovering = false;
    bool isPressed = false;
    return StatefulBuilder(
      builder: (context, setLocal) {
        return MouseRegion(
          onEnter: (_) => setLocal(() => isHovering = true),
          onExit: (_) => setLocal(() {
            isHovering = false;
            isPressed = false;
          }),
          child: GestureDetector(
            onTap: onTap,
            onTapDown: (_) => setLocal(() => isPressed = true),
            onTapUp: (_) => setLocal(() => isPressed = false),
            onTapCancel: () => setLocal(() => isPressed = false),
            child: AnimatedScale(
              scale: (isHovering || selected || isPressed) ? 1.03 : 1.0,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: width,
              height: 80,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    color.withOpacity(
                      isDark ? (selected ? 0.36 : 0.24) : (selected ? 0.2 : 0.16),
                    ),
                    isDark ? const Color(0xFF1E1F2C) : Colors.white,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? Colors.black.withOpacity(
                            (isHovering || selected || isPressed) ? 0.6 : 0.45,
                          )
                        : color.withOpacity(
                            (isHovering || selected || isPressed) ? 0.28 : 0.18,
                          ),
                    blurRadius: (isHovering || selected || isPressed) ? 20 : 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: 28,
                          width: 28,
                          decoration: BoxDecoration(
                            color: color.withOpacity(isDark ? 0.28 : 0.3),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            icon,
                            size: 16,
                            color: isDark ? Colors.white : color,
                          ),
                        ),
                        Text(
                          value,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget createTextField({
    required String name,
    required String labelText,
    dynamic initialValue,
    int maxLines = 1,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: FormBuilderTextField(
        name: name,
        initialValue: initialValue,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: labelText,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 5,
          ),
        ),
      ),
    );
  }

  void createTache() {
    var formKey = GlobalKey<FormBuilderState>();
    Get.bottomSheet(
      StatefulBuilder(
        builder: (BuildContext context, setState) {
          final media = MediaQuery.of(context);
          final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
          return Container(
            padding: const EdgeInsets.all(12),
            constraints: BoxConstraints(maxHeight: media.size.height * 1),
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(20),
                topLeft: Radius.circular(20),
              ),
              color: Theme.of(context).cardColor,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: media.viewInsets.bottom + 12),
              child: FormBuilder(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Ajouter une tâche",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDarkTheme ? Colors.white : Colors.black87,
                      ),
                    ),
                    createTextField(name: "nom", labelText: "nom de la tâche"),
                    createTextField(
                      name: "description",
                      labelText: "description de la tâche",
                    ),
                    FormBuilderDateTimePicker(
                      name: "startDate",
                      inputType: InputType.both,
                      initialValue: DateTime.now(),
                      decoration: InputDecoration(
                        labelText: "Date de debut",
                        hintText: "Choisir la date et l'heure",
                      ),
                    ),
                    FormBuilderDateTimePicker(
                      name: "endDate",
                      inputType: InputType.both,
                      initialValue: DateTime.now(),
                      decoration: InputDecoration(
                        labelText: "Date de fin",
                        hintText: "Choisir la date et l'heure",
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        final valid =
                            formKey.currentState?.saveAndValidate() ?? false;
                        if (!valid) return;
                        final value = formKey.currentState!.value;
                        await database?.tacheDao.createTache(
                          Tache(
                            null,
                            widget.userName,
                            value["nom"],
                            false,
                            value["startDate"].toString(),
                            value["endDate"].toString(),
                            value["description"],
                          ),
                        );
                        _showSuccessSnack('Tâche créée avec succès');
                        formKey.currentState!.reset();
                        setState(() {});
                        Get.back();
                      },
                      child: Text("Ajouter"),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }

  void updateTache({required Tache tache}) {
    print(tache.endDate);
    var formKey = GlobalKey<FormBuilderState>();
    Get.bottomSheet(
      StatefulBuilder(
        builder: (BuildContext context, setState) {
          final media = MediaQuery.of(context);
          final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
          return Container(
            padding: const EdgeInsets.all(15),
            constraints: BoxConstraints(maxHeight: media.size.height * 0.8),
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(20),
                topLeft: Radius.circular(20),
              ),
              color: Theme.of(context).cardColor,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: media.viewInsets.bottom + 12),
              child: FormBuilder(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Modifier la tache",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDarkTheme ? Colors.white : Colors.black87,
                      ),
                    ),
                    createTextField(
                      name: "nom",
                      labelText: "nom de la tache",
                      initialValue: tache.nom,
                    ),
                    createTextField(
                      name: "description",
                      labelText: "description de la tache",
                      initialValue: tache.description,
                    ),

                    FormBuilderDateTimePicker(
                      name: "startDate",
                      inputType: InputType.both,
                      initialValue: DateTime.tryParse(tache.startDate),
                      decoration: InputDecoration(
                        labelText: "Date de debut",
                        hintText: "Choisir la date et l'heure",
                      ),
                    ),

                    FormBuilderDateTimePicker(
                      name: "endDate",
                      inputType: InputType.both,
                      initialValue: DateTime.tryParse(tache.endDate),
                      decoration: InputDecoration(
                        labelText: "Date de fin",
                        hintText: "Choisir la date et l'heure",
                      ),
                    ),

                    ElevatedButton(
                      onPressed: () async {
                        final valid =
                            formKey.currentState?.saveAndValidate() ?? false;
                        if (!valid) return;
                        final value = formKey.currentState!.value;
                        await database?.tacheDao.updateTache(
                          Tache(
                            tache.id,
                            widget.userName,
                            value['nom'],
                            false,
                            value['startDate'].toString(),
                            value['endDate'].toString(),
                            value['description'],
                          ),
                        );
                        _showSuccessSnack('Tâche mise à jour avec succès');
                        setState(() {});
                        Get.back();
                      },
                      child: Text("Modifier"),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }

  void addSubtask(Tache tache) {
    var controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Ajouter une sous tâche", style: TextStyle(fontSize: 14)),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: "Nom de la sous tâche",
              hintStyle: TextStyle(fontSize: 11),
            ),
          ),
          actions: [
            Padding(
              padding: EdgeInsetsGeometry.all(5),
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Text("Annuler"),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final text = controller.text.trim();
                if (text.isNotEmpty) {
                  setState(() {
                    database?.subtacheDao.addSubtask(
                      Subtache(null, tache.id!, text, false),
                    );
                    setState(() {});
                  });
                }
                print(Text("oui"));
                Navigator.of(context).pop();
              },
              child: Text("Ajouter"),
            ),
          ],
        );
      },
    );
  }

  void editSubtask(Subtache subtask) {
    final controller = TextEditingController(text: subtask.nom);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Modifier la sous-tâche",
            style: TextStyle(fontSize: 14),
          ),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: "Nom de la sous-tâche",
              hintStyle: TextStyle(fontSize: 11),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Annuler"),
            ),
            ElevatedButton(
              onPressed: () async {
                final text = controller.text.trim();
                if (text.isNotEmpty) {
                  await database?.subtacheDao.updateSubtask(
                    Subtache(subtask.id, subtask.idTache, text, subtask.statut),
                  );
                  setState(() {});
                }
                Navigator.of(context).pop();
              },
              child: const Text("Modifier"),
            ),
          ],
        );
      },
    );
  }

  Widget creatItem(
    IconData icone,
    String titre, {
    Color color = Colors.black87,
  }) {
    return Row(
      children: [
        Icon(icone, size: 15, color: color),
        const SizedBox(width: 4),
        Text(
          titre,
          style: TextStyle(color: color, fontSize: 10),
        ),
      ],
    );
  }

  void _toggleTaskStatus(Tache tache) {
    final newStatus = !tache.statut;
    database?.tacheDao.updateStatut(
      Tache(
        tache.id,
        widget.userName,
        tache.nom,
        newStatus,
        tache.startDate,
        tache.endDate,
        tache.description,
      ),
    );
    if (newStatus) {
      _showSuccessSnack('Terminée avec succès');
    }
  }

  void _showSuccessSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<bool> _confirmDeleteTask(Tache tache) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Supprimer cette tâche ?'),
          content: Text('Êtes-vous sûr de vouloir supprimer "${tache.nom}" ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text(
                'Supprimer',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return false;

    await database?.tacheDao.deleteTache(
      Tache(
        tache.id,
        widget.userName,
        tache.nom,
        false,
        tache.startDate,
        tache.endDate,
        tache.description,
      ),
    );
    _showSuccessSnack('Tâche supprimée avec succès');
    setState(() {});
    return true;
  }

  bool _isTaskOverdue(Tache tache, DateTime referenceNow) {
    final referenceDate = tache.endDateParsed ?? tache.startDateParsed;
    if (referenceDate == null) return false;
    return !tache.statut && referenceDate.isBefore(referenceNow);
  }

  Widget _buildDismissibleTask(Tache tache, DateTime now, bool isDark) {
    return Dismissible(
      key: ValueKey('task-${tache.id ?? tache.nom}-${tache.startDate}'),
      direction: DismissDirection.endToStart,
      background: _deleteBackground(),
      confirmDismiss: (_) => _confirmDeleteTask(tache),
      child: createCard(tache: tache, now: now, isDark: isDark),
    );
  }

  Widget _deleteBackground() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: const [
          Icon(Icons.delete_outline, color: Colors.redAccent),
          SizedBox(width: 8),
          Text(
            'Supprimer',
            style: TextStyle(
              color: Colors.redAccent,
              fontWeight: FontWeight.w700,
            ),
            
          ),
        ],
      ),
    );
  }

  Widget createCard({
    required Tache tache,
    required DateTime now,
    required bool isDark,
  }) {
    final isExpanded = _expandedTaskId == tache.id;
    final bool isOverdue = _isTaskOverdue(tache, now);
    final cardColor = isDark ? const Color(0xFF1F2333) : Colors.blue.shade50;
    final textColor = isDark ? Colors.white : Colors.black;
    final subtitleColor = isDark ? Colors.white70 : Colors.black87;
    return Padding(
      padding: EdgeInsetsGeometry.symmetric(horizontal: 10, vertical: 6),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _expandedTaskId = isExpanded ? null : tache.id;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          constraints: BoxConstraints(minHeight: 72),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark ? Colors.white12 : Colors.transparent,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                activeColor: Colors.green,
                shape: CircleBorder(),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                value: tache.statut,
                onChanged: (value) => _toggleTaskStatus(tache),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        creatItem(
                          Icons.calendar_month,
                          tache.dateFormatted,
                          color: subtitleColor,
                        ),
                        const SizedBox(width: 12),
                        creatItem(
                          Icons.timer,
                          tache.timeFormatted,
                          color: subtitleColor,
                        ),
                        const Spacer(),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: 18,
                          color: subtitleColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tache.nom,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (isOverdue)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.red.withOpacity(0.3)
                                : Colors.red.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "En retard",
                            style: TextStyle(
                              color: isDark
                                  ? Colors.red.shade200
                                  : Colors.redAccent,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    if (isExpanded)
                      StreamBuilder(
                        stream: database?.subtacheDao.findChildByParent(
                          tache.id!,
                        ),

                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            List<Subtache?> subtasks =
                                snapshot.data as List<Subtache>;
                            return ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: subtasks.length,
                              itemBuilder: (context, i) {
                                return Padding(
                                  padding: EdgeInsetsGeometry.symmetric(
                                    vertical: 4,
                                  ),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Checkbox(
                                          value: subtasks[i]!.statut,
                                          onChanged: (value) {
                                            setState(() {
                                              database?.subtacheDao
                                                  .updateStatut(
                                                Subtache(
                                                  subtasks[i]!.id,
                                                  subtasks[i]!.idTache,
                                                  subtasks[i]!.nom,
                                                  !subtasks[i]!.statut,
                                                ),
                                              );
                                            });
                                          },
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          side: BorderSide(
                                            color: isDark
                                                ? Colors.white54
                                                : Colors.black54,
                                            width: 1.3,
                                          ),
                                          activeColor: Colors.green,
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          visualDensity:
                                              VisualDensity.compact,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            subtasks[i]!.nom,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: textColor,
                                            ),
                                          ),
                                        ),
                                        PopupMenuButton<int>(
                                          icon: Icon(
                                            Icons.more_vert,
                                            size: 18,
                                            color: isDark
                                                ? Colors.white70
                                                : Colors.black54,
                                          ),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                            minWidth: 32,
                                            minHeight: 32,
                                          ),
                                          tooltip: 'Options',
                                          onSelected: (value) async {
                                            final sub = subtasks[i]!;
                                            if (value == 1) {
                                              editSubtask(sub);
                                            } else if (value == 2) {
                                              await database?.subtacheDao
                                                  .deleteSubtask(sub);
                                              setState(() {});
                                            }
                                          },
                                          itemBuilder: (context) => [
                                            PopupMenuItem(
                                              value: 1,
                                              child: Row(
                                                children: const [
                                                  Icon(
                                                    Icons.edit_outlined,
                                                    size: 16,
                                                    color: Colors.black87,
                                                  ),
                                                  SizedBox(width: 8),
                                                  Text('Modifier'),
                                                ],
                                              ),
                                            ),
                                            PopupMenuItem(
                                              value: 2,
                                              child: Row(
                                                children: const [
                                                  Icon(
                                                    Icons.delete_outline,
                                                    size: 16,
                                                    color: Colors.redAccent,
                                                  ),
                                                  SizedBox(width: 8),
                                                  Text('Supprimer'),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          }
                          ;

                          return SizedBox.shrink();
                        },
                      ),
                    if (isExpanded)
                      TextButton.icon(
                        onPressed: () => addSubtask(tache),
                        icon: Icon(Icons.add, size: 16),
                        label: Text(
                          "Ajouter sous-tache",
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.blue.shade200 : null,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size(0, 26),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          foregroundColor:
                              isDark ? Colors.blue.shade200 : Colors.blueAccent,
                        ),
                      ),
                  ],
                ),
              ),
              PopupMenuButton(
                icon: Icon(
                  Icons.more_horiz_rounded,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
                onSelected: (value) async {
                  if (value == 2) {
                    await _confirmDeleteTask(tache);
                  } else if (value == 1) {
                    updateTache(tache: tache);
                  } else if (value == 3) {
                    Get.bottomSheet(
                      SingleChildScrollView(
                        child: Container(
                          padding: EdgeInsets.all(20),
                          constraints: BoxConstraints(
                            maxHeight:
                                MediaQuery.of(context).size.height * 0.75,
                          ),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(20),
                              topLeft: Radius.circular(20),
                            ),
                            color: Colors.white,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ListTile(
                                title: Text(
                                  "Details sur la tache",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 18,
                                  ),
                                ),
                                subtitle: Text(
                                  tache.nom,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _InfoRow(
                                      icon: Icons.calendar_today,
                                      label: "Date d'echeance",
                                      value: tache.dateFormatte,
                                    ),
                                    const SizedBox(height: 16),
                                    _InfoRow(
                                      icon: Icons.access_time,
                                      label: "Heure",
                                      value: tache.timeFormatte,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.notes,
                                      size: 18,
                                      color: Colors.grey.shade600,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Description",
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey.shade700,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            tache.description,
                                            style: const TextStyle(
                                              color: Colors.black,
                                              fontSize: 12,
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                },
                itemBuilder: (context) {
                  return [
                    PopupMenuItem(value: 1, child: Text("Modifier")),
                    PopupMenuItem(value: 2, child: Text("Supprimer")),
                    PopupMenuItem(value: 3, child: Text("Voir details")),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showTaskListSheet(BuildContext context, String userName) {
  DateTime selectedDate = DateTime.now();
  final colors = [
    const Color(0xFFE9EDF3), // soft gray-blue
    const Color(0xFFDDE2E8), // light gray
    const Color(0xFFF1E8E0), // light warm beige
    const Color(0xFFE8F0E6), // pale green-gray
    const Color(0xFFEEF0F5), // near-white gray
  ];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final isDarkTheme = Theme.of(ctx).brightness == Brightness.dark;
          final days = List.generate(30, (i) {
            final d = DateTime.now().add(Duration(days: i));
            return DateTime(d.year, d.month, d.day);
          });
          return Container(
            height: MediaQuery.of(ctx).size.height * 0.86,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDarkTheme
                    ? const [Color(0xFF0F1321), Color(0xFF161B2E)]
                    : const [Color(0xFFEFF4FF), Color(0xFFF6F8FF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 16,
                          ),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "Mes tâches",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isDarkTheme ? Colors.white : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: StreamBuilder<List<Tache>?>(
                      stream:
                          database?.tacheDao.findAlltache(userName) ??
                          const Stream<List<Tache>?>.empty(),
                      initialData: const <Tache>[],
                      builder: (context, snapshot) {
                        final tasks = snapshot.data ?? [];
                        bool sameDay(DateTime a, DateTime b) =>
                            a.year == b.year &&
                            a.month == b.month &&
                            a.day == b.day;

                        final today = DateTime.now();
                        final fallback = List.generate(60, (i) {
                          final d = today.add(Duration(days: i));
                          return DateTime(d.year, d.month, d.day);
                        });
                        final taskDays = tasks
                            .map((t) => t.startDateParsed)
                            .where((d) => d != null)
                            .map((d) => DateTime(d!.year, d!.month, d!.day))
                            .toList();

                        final List<DateTime> days = [];
                        for (final d in [...fallback, ...taskDays]) {
                          if (!days.any((e) => sameDay(e, d))) {
                            days.add(d);
                          }
                        }
                        days.sort((a, b) => a.compareTo(b));

                        if (!days.any((d) => sameDay(d, selectedDate)) &&
                            days.isNotEmpty) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            setModalState(() => selectedDate = days.first);
                          });
                        }

                        final filtered =
                            tasks.where((t) {
                              final d = t.startDateParsed;
                              if (d == null) return false;
                              return sameDay(d, selectedDate);
                            }).toList()..sort((a, b) {
                              final aDate = a.startDateParsed ?? DateTime.now();
                              final bDate = b.startDateParsed ?? DateTime.now();
                              return aDate.compareTo(bDate);
                            });

                        final Set<DateTime> daysWithTasks = {};
                        for (final t in tasks) {
                          final d = t.startDateParsed;
                          if (d == null) continue;
                          daysWithTasks.add(DateTime(d.year, d.month, d.day));
                        }

                        final dayScroller = SizedBox(
                          height: 54,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                for (int i = 0; i < days.length; i++) ...[
                                  _DayChip(
                                    date: days[i],
                                    selected: sameDay(days[i], selectedDate),
                                    hasTasks: daysWithTasks.any(
                                      (d) => sameDay(d, days[i]),
                                    ),
                                    isDark: isDarkTheme,
                                    onTap: () => setModalState(
                                      () => selectedDate = days[i],
                                    ),
                                  ),
                                  if (i != days.length - 1)
                                    const SizedBox(width: 10),
                                ],
                              ],
                            ),
                          ),
                        );

                        if (filtered.isEmpty) {
                          return Column(
                            children: [
                              dayScroller,
                              const SizedBox(height: 12),
                              Expanded(
                                child: Center(
                                  child: Text(
                                    "Aucune tâche pour ce jour",
                                    style: TextStyle(
                                      color: isDarkTheme
                                          ? Colors.white70
                                          : Colors.black87,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }

                        Color cardColor(Tache t) {
                          final now = DateTime.now();
                          final start = t.startDateParsed ?? now;
                          final end = t.endDateParsed ?? start;
                          final isOverdue = end.isBefore(now) && !t.statut;
                          if (isDarkTheme) {
                            if (t.statut) return const Color(0xFF1E3227);
                            if (isOverdue) return const Color(0xFF3C1F1F);
                            if (start.isAfter(now)) {
                              return const Color(0xFF1F2943);
                            }
                            return const Color(0xFF352820);
                          }
                          if (t.statut) return const Color(0xFFE8F7ED);
                          if (isOverdue) return const Color(0xFFFBE7E0);
                          if (start.isAfter(now)) {
                            return const Color(0xFFE6F0FF);
                          }
                          return const Color(0xFFFDF0E3);
                        }

                        return Column(
                          children: [
                            dayScroller,
                            const SizedBox(height: 12),
                            Expanded(
                              child: ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  8,
                                  16,
                                  26,
                                ),
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final t = filtered[index];
                                  final bg = cardColor(t);
                                  final timeLabel = t.startDateParsed != null
                                      ? DateFormat(
                                          'hh:mm a',
                                        ).format(t.startDateParsed!)
                                      : '';
                                  final textPrimary = isDarkTheme
                                      ? Colors.white
                                      : const Color(0xFF1F2933);
                                  final textSecondary = isDarkTheme
                                      ? Colors.white70
                                      : const Color(0xFF4B5563);
                                  final descColor = isDarkTheme
                                      ? Colors.white60
                                      : const Color(0xFF6B7280);
                                  final dotColor = isDarkTheme
                                      ? Colors.blue.shade200
                                      : const Color(0xFF4B7BEC);
                                  final lineColor = isDarkTheme
                                      ? Colors.white12
                                      : const Color(0xFFE5E7EB);
                                  final statusBg = isDarkTheme
                                      ? Colors.white.withOpacity(0.12)
                                      : Colors.white.withOpacity(0.9);
                                  final statusColor = t.statut
                                      ? (isDarkTheme
                                          ? Colors.greenAccent
                                          : const Color(0xFF2F855A))
                                      : (isDarkTheme
                                          ? Colors.white70
                                          : const Color(0xFF6B7280));
                                  final isLast = index == filtered.length - 1;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          children: [
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                color: dotColor,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            if (!isLast)
                                              Container(
                                                width: 2,
                                                height: 60,
                                                color: lineColor,
                                              ),
                                          ],
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 14,
                                              horizontal: 14,
                                            ),
                                            decoration: BoxDecoration(
                                              color: bg,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black12
                                                      .withOpacity(0.07),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        t.nom,
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: textPrimary,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        timeLabel,
                                                        style: TextStyle(
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: textSecondary,
                                                        ),
                                                      ),
                                                      if (t
                                                          .description
                                                          .isNotEmpty) ...[
                                                        const SizedBox(
                                                          height: 4,
                                                        ),
                                                       Text(
                                                         t.description,
                                                         maxLines: 2,
                                                         overflow: TextOverflow
                                                             .ellipsis,
                                                          style: TextStyle(
                                                                fontSize: 12,
                                                                color:
                                                                    descColor,
                                                              ),
                                                        ),
                                                      ],
                                                      const SizedBox(height: 6),
                                                      Text(
                                                        t.dateFormatted,
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: textSecondary,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.end,
                                                  children: [
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 10,
                                                            vertical: 5,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: statusBg,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        t.statut
                                                            ? "Done"
                                                            : "Pending",
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: statusColor,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 12),
                                                    Icon(
                                                      Icons.more_horiz,
                                                      size: 18,
                                                      color: textSecondary,
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _DayChip extends StatelessWidget {
  final DateTime date;
  final bool selected;
  final bool hasTasks;
  final VoidCallback onTap;
  final bool isDark;

  const _DayChip({
    required this.date,
    required this.selected,
    required this.hasTasks,
    required this.onTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final label = DateFormat('E').format(date);
    final dayNum = date.day.toString().padLeft(2, '0');
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 58,
        decoration: BoxDecoration(
          color: selected
              ? (isDark
                  ? Colors.blue.shade200.withOpacity(0.22)
                  : Colors.blue.shade100)
              : (isDark ? const Color(0xFF1A2032) : Colors.white),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(isDark ? 0.2 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
          border: Border.all(
            color: selected
                ? (isDark ? Colors.blueAccent : Colors.blue)
                : Colors.transparent,
            width: 1.2,
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              DateFormat('MMM').format(date).toUpperCase(),
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w600,
                color: selected
                    ? (isDark ? Colors.white : Colors.blue.shade900)
                    : (isDark ? Colors.white70 : Colors.black54),
                height: 1.0,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 7,
                fontWeight: FontWeight.w700,
                color: selected
                    ? (isDark ? Colors.white : Colors.blue.shade900)
                    : (isDark ? Colors.white : Colors.black87),
                height: 1.0,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              dayNum,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: selected
                    ? (isDark ? Colors.white : Colors.blue.shade900)
                    : (isDark ? Colors.white : Colors.black87),
                height: 1.0,
              ),
            ),
            if (hasTasks) ...[
              const SizedBox(height: 2),
              Container(
                height: 2,
                width: 12,
                decoration: BoxDecoration(
                  color: isDark ? Colors.blue.shade200 : Colors.blue.shade700,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
// end _HomeScreenState

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: Colors.grey.shade600),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
