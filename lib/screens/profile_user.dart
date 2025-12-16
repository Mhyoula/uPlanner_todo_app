import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:todo/screens/info_sheet.dart';
import 'package:todo/screens/login_page.dart';
import 'package:todo/services/session.dart';

class ProfileUser extends StatefulWidget {
  final String userName;
  final String email;

  const ProfileUser({
    super.key,
    required this.userName,
    required this.email,
  });

  @override
  State<ProfileUser> createState() => _ProfileUserState();
}

class _ProfileUserState extends State<ProfileUser> {
  late String _currentName;
  late String _currentEmail;

  @override
  void initState() {
    super.initState();
    _currentName = widget.userName;
    _currentEmail = widget.email;
  }

  String get _initial {
    final trimmed = _currentName.trim();
    return trimmed.isNotEmpty ? trimmed[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF4F8CFF);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final avatarTextColor = isDark ? Colors.white : Colors.black87;
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop({
          'name': _currentName,
          'email': _currentEmail,
        });
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).appBarTheme.backgroundColor ??
              Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
          iconTheme: IconThemeData(
            color: Theme.of(context).iconTheme.color,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.of(context).pop({
                'name': _currentName,
                'email': _currentEmail,
              });
            },
          ),
          title: Text(
            'Profil',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 12),
            CircleAvatar(
              radius: 38,
              backgroundColor:
                  isDark ? primary.withOpacity(0.25) : primary.withOpacity(0.15),
              child: Text(
                _initial,
                style: TextStyle(
                  color: avatarTextColor,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _currentName,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              _currentEmail,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: (Theme.of(context).textTheme.bodyMedium?.color ??
                            Colors.black87)
                        .withOpacity(0.7),
                  ),
            ),
            const SizedBox(height: 18),
            Column(
              children: [
                _ProfileTile(
                  icon: Icons.person_outline,
                  title: 'Informations',
                  subtitle: 'Consultez vos informations',
                  onTap: () async {
                    final result =
                        await Navigator.of(context).push<Map<String, String>>(
                      MaterialPageRoute(
                        builder: (_) => InfoSheet(
                          name: _currentName,
                          email: _currentEmail,
                          initial: _initial,
                          onSave: (newName, newEmail) async {
                            await Session.updateProfile(
                              _currentEmail,
                              newEmail: newEmail,
                              name: newName,
                            );
                            return true;
                          },
                        ),
                      ),
                    );
                    if (result != null && mounted) {
                      setState(() {
                        _currentName = result['name'] ?? _currentName;
                        _currentEmail = result['email'] ?? _currentEmail;
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                _ProfileTile(
                  icon: Icons.lock_outline,
                  title: 'Sécurité',
                  subtitle: 'Changer de mot de passe',
                  onTap: () {},
                ),
                const SizedBox(height: 10),
                _ProfileTile(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: 'Préférences d’alertes',
                  onTap: () {},
                ),
              ],
            ),
            
            const SizedBox(height: 14),
            TextButton(
              onPressed: () async {
                await Session.clearUser();
                if (!mounted) return;
                Navigator.of(context).pop({
                  'name': _currentName,
                  'email': _currentEmail,
                });
                Get.offAll(() => const LoginPage());
              },
              child: const Text(
                ' Se déconnecter',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
        ),
      ),
    );
  }

}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = const Color(0xFF4F8CFF);
    final tileColor =
        isDark ? const Color(0xFF1A1F2F) : Colors.white;
    final shadowColor =
        isDark ? Colors.black.withOpacity(0.35) : Colors.black12;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(
            color: isDark ? Colors.white12 : const Color(0xFFE5E7EB),
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: isDark
                    ? primary.withOpacity(0.22)
                    : primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: isDark ? Colors.white54 : Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
          ],
        ),
      ),
    );
  }
}
