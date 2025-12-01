import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:todo/screens/home_screen.dart';
import 'package:todo/screens/login_page.dart';
import 'package:todo/services/session.dart';
import 'package:todo/widgets/uplanner_logo.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final formKey = GlobalKey<FormBuilderState>();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _rememberMe = true;

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF3B82F6);
    const darkText = Color(0xFF1C1F30);
    return Scaffold(
      backgroundColor: const Color(0xFFEFF5FB),
      body: Stack(
        children: [
          Positioned(
            top: -120,
            left: -60,
            child: _circle(primary.withOpacity(0.12), 240),
          ),
          Positioned(
            bottom: -80,
            right: -40,
            child: _circle(const Color(0xFF9EC5FF).withOpacity(0.26), 220),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      const UPlannerLogo(
                        size: 68,
                        showText: false,
                        showFrame: false,
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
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
                            const Text(
                              "Créez un compte",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: darkText,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              "Inscrivez vous pour gerer vos taches",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            FormBuilder(
                              key: formKey,
                              child: Column(
                                children: [
                                  _textField(
                                    icone: Icons.person_outline,
                                    name: "name",
                                    labelText: "Nom",
                                    validator: FormBuilderValidators.required(),
                                  ),
                                  const SizedBox(height: 10),
                                  _textField(
                                    icone: Icons.email_outlined,
                                    name: "email",
                                    labelText: "Email",
                                    validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(),
                                      FormBuilderValidators.email(),
                                    ]),
                                  ),
                                  const SizedBox(height: 10),
                                  _textField(
                                    icone: Icons.lock_outline,
                                    name: "password",
                                    labelText: "Mot de passe",
                                    validator: FormBuilderValidators.required(),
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
                                  const SizedBox(height: 10),
                                  _textField(
                                    icone: Icons.lock_outline,
                                    name: "confirmPassword",
                                    labelText: "Confirmer le mot de passe",
                                    validator: FormBuilderValidators.required(),
                                    obscureText: _obscureConfirm,
                                    suffix: IconButton(
                                      onPressed: () => setState(
                                        () =>
                                            _obscureConfirm = !_obscureConfirm,
                                      ),
                                      icon: Icon(
                                        _obscureConfirm
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: Colors.blueGrey,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Checkbox(
                                        value: _rememberMe,
                                        onChanged: (v) => setState(
                                          () => _rememberMe = v ?? true,
                                        ),
                                        activeColor: primary,
                                        checkColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        visualDensity: VisualDensity.compact,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      const Text(
                                        "Se souvenir de moi",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF1C1F30),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            _primaryButton(
                              label: "Inscription",
                              onPressed: () async {
                                if (formKey.currentState?.saveAndValidate() ??
                                    false) {
                                  final name =
                                      formKey.currentState!.value['name']
                                          ?.toString() ??
                                      '';
                                  final email =
                                      formKey.currentState!.value['email']
                                          ?.toString() ??
                                      '';
                                  if (_rememberMe) {
                                    await Session.saveUser(name, email: email);
                                  } else {
                                    await Session.clearUser();
                                  }
                                  Get.offAll(() => HomeScreen(userName: name));
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Déjà inscrit ? ",
                            style: TextStyle(color: darkText, fontSize: 13),
                          ),
                          TextButton(
                            onPressed: () {
                              Get.to(() => const LoginPage());
                            },
                            child: const Text(
                              "Connectez-vous",
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _textField({
    required IconData icone,
    required String name,
    required String labelText,
    dynamic initialValue,
    int maxLines = 1,
    FormFieldValidator<String>? validator,
    bool obscureText = false,
    Widget? suffix,
  }) {
    const primary = Color(0xFF3B82F6);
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
          fillColor: const Color(0xFFF7F9FC),
          prefixIcon: Icon(icone, color: primary),
          suffixIcon: suffix,
          labelText: labelText,
          labelStyle: const TextStyle(color: Colors.black54, fontSize: 13),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E6EE)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primary, width: 1.4),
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
