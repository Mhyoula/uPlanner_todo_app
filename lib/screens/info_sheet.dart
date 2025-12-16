import 'package:flutter/material.dart';

class InfoSheet extends StatefulWidget {
  final String name;
  final String email;
  final String initial;
  final Future<bool> Function(String name, String email)? onSave;

  const InfoSheet({
    super.key,
    required this.name,
    required this.email,
    required this.initial,
    this.onSave,
  });

  @override
  State<InfoSheet> createState() => _InfoSheetState();
}

class _InfoSheetState extends State<InfoSheet> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  bool _editing = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String get _initial {
    final trimmed = _nameController.text.trim();
    return trimmed.isNotEmpty ? trimmed[0].toUpperCase() : widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldColor =
        isDark ? const Color(0xFF0F111C) : Theme.of(context).scaffoldBackgroundColor;
    return Scaffold(
      backgroundColor: scaffoldColor,
      appBar: AppBar(
        title: const Text('Mes informations'),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _saving
                    ? null
                    : () {
                        if (_editing) {
                          _handleSave();
                        } else {
                          setState(() {
                            _editing = true;
                            _error = null;
                          });
                        }
                      },
                child: Text(_editing ? 'Enregistrer' : 'Modifier'),
              ),
            ),
            const SizedBox(height: 10),
            if (_error != null) ...[
              Text(
                _error!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
              const SizedBox(height: 12),
            ],
            if (!_editing) ...[
              _InfoRow(
                icon: Icons.person_outline,
                label: 'Nom complet',
                value: _nameController.text,
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.email_outlined,
                label: 'Email',
                value: _emailController.text,
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.badge_outlined,
                label: 'Initiale',
                value: _initial,
              ),
            ] else ...[
              _EditableField(
                controller: _nameController,
                label: 'Nom complet',
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 12),
              _EditableField(
                controller: _emailController,
                label: 'Email',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
            ],
            if (_saving) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _handleSave() async {
    final newName = _nameController.text.trim();
    final newEmail = _emailController.text.trim();
    if (newName.isEmpty) {
      setState(() => _error = 'Le nom est obligatoire');
      return;
    }
    final emailReg = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    if (!emailReg.hasMatch(newEmail)) {
      setState(() => _error = 'Email invalide');
      return;
    }
    if (widget.onSave == null) {
      setState(() {
        _editing = false;
        _error = null;
      });
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final success = await widget.onSave!(newName, newEmail);
    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop({
        'name': newName,
        'email': newEmail,
      });
    } else {
      setState(() {
        _error = 'Impossible de mettre à jour';
      });
    }
    if (mounted) {
      setState(() => _saving = false);
    }
  }
}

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(icon, size: 20, color: isDark ? Colors.white70 : Colors.grey.shade600),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white54 : Colors.grey,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EditableField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;

  const _EditableField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: isDark ? const Color(0xFF1B1F30) : const Color(0xFFF4F6FB),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
