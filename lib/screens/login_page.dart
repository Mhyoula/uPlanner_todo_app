import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:todo/screens/home_screen.dart';
import 'package:todo/screens/inscription_page.dart';
import 'package:todo/services/session.dart';
import 'package:todo/widgets/uplanner_logo.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormBuilderState>();
  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF3B82F6);
    const darkText = Color(0xFF1C1F30);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldColor =
        isDark ? const Color(0xFF0F111C) : const Color(0xFFEFF5FB);
    final cardColor = isDark ? const Color(0xFF1B2233) : Colors.white;
    final mutedText = isDark ? Colors.white70 : Colors.black54;
    final media = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: scaffoldColor,
      body: Stack(
        children: [
          Positioned(
            top: -media.size.height * 0.16,
            left: -media.size.width * 0.18,
            child: _circle(
              isDark ? const Color(0xFF1F2740) : primary.withOpacity(0.12),
              media.size.width * 0.7,
            ),
          ),
          Positioned(
            bottom: -media.size.height * 0.14,
            right: -media.size.width * 0.16,
            child: _circle(
              isDark
                  ? const Color(0xFF1A1F33)
                  : const Color(0xFF9EC5FF).withOpacity(0.26),
              media.size.width * 0.65,
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      18,
                      12,
                      18,
                      media.viewInsets.bottom + 16,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 460,
                        minHeight:
                            constraints.maxHeight - media.padding.vertical,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 6),
                          const UPlannerLogo(
                            size: 68,
                            showText: false,
                            showFrame: false,
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12.withOpacity(0.04),
                                  blurRadius: 10,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "Connectez-vous",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? Colors.white : darkText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "Continuez pour accéder à vos tâches",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: mutedText,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                FormBuilder(
                                  key: formKey,
                                  child: Column(
                                    children: [
                                      _textField(
                                        context: context,
                                        icone: Icons.email_outlined,
                                        name: "email",
                                        labelText: "Email",
                                        validator:
                                            FormBuilderValidators.compose([
                                          FormBuilderValidators.required(),
                                          FormBuilderValidators.email(),
                                        ]),
                                      ),

                                      const SizedBox(height: 5),

                                      _textField(
                                        context: context,
                                        icone: Icons.lock_outline,
                                        name: "password",
                                        labelText: "Mot de passe",
                                        validator:
                                            FormBuilderValidators.required(),
                                        obscureText: _obscurePassword,
                                        suffix: IconButton(
                                          onPressed: () => setState(
                                            () => _obscurePassword =
                                                !_obscurePassword,
                                          ),
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            color: Colors.blueGrey,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () {},
                                    style: TextButton.styleFrom(
                                      foregroundColor: primary,
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  child: Text(
                                    "Mot de passe oublié ?",
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? Colors.blue.shade200 : null,
                                    ),
                                  ),
                                ),
                                ),
                                const SizedBox(height: 6),
                                _primaryButton(
                                  label: "Connexion",
                                  onPressed: () async {
                                    final ok = formKey.currentState
                                            ?.saveAndValidate() ??
                                        false;
                                    if (!ok) return;
                                    final enteredEmail = formKey
                                        .currentState!
                                        .value['email']
                                        ?.toString();
                                    final enteredPassword = formKey
                                        .currentState!
                                        .value['password']
                                        ?.toString();
                                    if (enteredEmail == null) return;
                                    final userName =
                                        await Session.loadUserByEmail(
                                      enteredEmail,
                                    );
                                    if (userName == null) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: const Text(
                                            "Email inconnu,inscrivez vous d'abord",
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                          backgroundColor:
                                              const Color(0xFF6C63FF),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    final passwordOk =
                                        await Session.validatePassword(
                                      enteredEmail,
                                      enteredPassword ?? '',
                                    );
                                    if (!passwordOk) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: const Text(
                                            "Mot de passe incorrect",
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                          backgroundColor: Colors.redAccent,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    if (_rememberMe) {
                                      await Session.rememberUser(
                                        userName,
                                        email: enteredEmail,
                                      );
                                    } else {
                                      await Session.clearUser();
                                    }
                                    Get.offAll(
                                      () => HomeScreen(userName: userName),
                                    );
                                  },
                                ),
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Checkbox(
                                        value: _rememberMe,
                                        onChanged: (v) => setState(
                                          () => _rememberMe = v ?? true,
                                        ),
                                        activeColor: primary,
                                        checkColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        visualDensity:
                                            VisualDensity.compact,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        "Se souvenir de moi",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: isDark
                                              ? Colors.white70
                                              : const Color(0xFF1C1F30),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,

                            children: [
                              Text(
                                "Pas de compte ? ",
                                style: TextStyle(
                                  color: isDark ? Colors.white70 : darkText,
                                  fontSize: 13,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Get.to(() => const RegisterPage());
                                },
                                child: Text(
                                  "Inscrivez-vous",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark
                                        ? Colors.blue.shade200
                                        : primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _textField({
    required BuildContext context,
    required icone,
    required String name,
    required String labelText,
    dynamic initialValue,
    int maxLines = 1,
    FormFieldValidator<String>? validator,
    bool obscureText = false,
    Widget? suffix,
  }) {
    const primary = Color(0xFF3B82F6);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? const Color(0xFF12172A) : const Color(0xFFF7F9FC);
    final borderColor = isDark ? Colors.white24 : const Color(0xFFE0E6EE);
    final focusedColor = isDark ? Colors.blueAccent : primary;
    final labelColor = isDark ? Colors.white70 : Colors.black54;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: FormBuilderTextField(
        name: name,
        initialValue: initialValue,
        maxLines: maxLines,
        validator: validator,
        obscureText: obscureText,
        decoration: InputDecoration(
          hintStyle: const TextStyle(fontSize: 14),
          filled: true,
          fillColor: fillColor,
          prefixIcon: Icon(icone, color: primary),
          suffixIcon: suffix,
          labelText: labelText,
          labelStyle: TextStyle(color: labelColor, fontSize: 13),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: focusedColor, width: 1.4),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 10,
          ),
        ),
        style: const TextStyle(fontSize: 14),
      ),
    );
  }

  Widget _primaryButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    const gradient = LinearGradient(
      colors: [Color(0xFF4F8CFF), Color(0xFF2E6EF2)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          elevation: 6,
          backgroundColor: Colors.transparent,
          shadowColor: const Color(0xFF2E6EF2).withOpacity(0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _circle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
