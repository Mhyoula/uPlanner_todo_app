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
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _rememberMe = true;

  @override
  void initState() {
    super.initState();
    _passwordFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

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
                      16,
                      18,
                      media.viewInsets.bottom + 18,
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
                                  "Créez un compte",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? Colors.white : darkText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "Inscrivez vous pour gerer vos taches",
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
                                        icone: Icons.person_outline,
                                        name: "name",
                                        labelText: "Nom",
                                        validator:
                                            FormBuilderValidators.required(),
                                      ),
                                      const SizedBox(height: 10),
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
                                      const SizedBox(height: 10),
                                      _textField(
                                        context: context,
                                        icone: Icons.lock_outline,
                                        name: "password",
                                        labelText: "Mot de passe",
                                        controller: _passwordController,
                                        focusNode: _passwordFocus,
                                        validator: _validatePassword,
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
                                      const SizedBox(height: 4),
                                      ValueListenableBuilder<TextEditingValue>(
                                        valueListenable: _passwordController,
                                        builder: (_, value, __) {
                                          final strength = _passwordStrength(
                                            value.text,
                                          );
                                          final shouldShow =
                                              value.text.isNotEmpty &&
                                              (_passwordFocus.hasFocus ||
                                                  strength !=
                                                      _PasswordStrength.strong);
                                          if (!shouldShow) {
                                            return const SizedBox.shrink();
                                          }
                                          return _PasswordStrengthIndicator(
                                            strength: strength,
                                            password: value.text,
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 10),
                                      _textField(
                                        context: context,
                                        icone: Icons.lock_outline,
                                        name: "confirmPassword",
                                        labelText: "Confirmer le mot de passe",
                                        controller: _confirmController,
                                        validator: _validateConfirmation,
                                        obscureText: _obscureConfirm,
                                        suffix: IconButton(
                                          onPressed: () => setState(
                                            () => _obscureConfirm =
                                                !_obscureConfirm,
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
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
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            visualDensity:
                                                VisualDensity.compact,
                                            materialTapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                          ),
                                          Text(
                                            "Se souvenir de moi",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isDark
                                                  ? Colors.white70
                                                  : const Color(0xFF1C1F30),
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
                                    if (formKey.currentState
                                            ?.saveAndValidate() ??
                                        false) {
                                      final name =
                                          formKey.currentState!.value['name']
                                              ?.toString() ??
                                          '';
                                      final email =
                                          formKey.currentState!.value['email']
                                              ?.toString() ??
                                          '';
                                      final password = formKey
                                              .currentState!.value['password']
                                              ?.toString() ??
                                          '';
                                      await Session.saveCredentials(
                                        name,
                                        email: email,
                                        password: password,
                                      );
                                      if (_rememberMe) {
                                        await Session.rememberUser(
                                          name,
                                          email: email,
                                        );
                                      } else {
                                        await Session.clearUser();
                                      }
                                      Get.offAll(
                                        () => HomeScreen(userName: name),
                                      );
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
                              Text(
                                "Déjà inscrit ? ",
                                style: TextStyle(
                                  color: isDark ? Colors.white70 : darkText,
                                  fontSize: 13,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Get.to(() => const LoginPage());
                                },
                                child: Text(
                                  "Connectez-vous",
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
    required IconData icone,
    required String name,
    required String labelText,
    dynamic initialValue,
    int maxLines = 1,
    FormFieldValidator<String>? validator,
    bool obscureText = false,
    Widget? suffix,
    TextEditingController? controller,
    FocusNode? focusNode,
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
        controller: controller,
        focusNode: focusNode,
        name: name,
        initialValue: initialValue,
        maxLines: maxLines,
        validator: validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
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

  String? _validatePassword(String? value) {
    final pwd = value ?? '';
    if (pwd.length < 8) return 'Au moins 8 caractères';
    if (!RegExp(r'[a-z]').hasMatch(pwd)) return 'Ajoutez une minuscule';
    if (!RegExp(r'[A-Z]').hasMatch(pwd)) return 'Ajoutez une majuscule';
    if (!RegExp(r'\d').hasMatch(pwd)) return 'Ajoutez un chiffre';

    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirmez votre mot de passe';
    }
    if (value != _passwordController.text) {
      return 'Les mots de passe ne correspondent pas';
    }
    return null;
  }

  _PasswordStrength _passwordStrength(String pwd) {
    if (pwd.isEmpty) return _PasswordStrength.weak;
    var score = 0;
    final hasLower = RegExp(r'[a-z]').hasMatch(pwd);
    final hasUpper = RegExp(r'[A-Z]').hasMatch(pwd);
    final hasDigit = RegExp(r'\d').hasMatch(pwd);

    if (pwd.length >= 4) score++;
    if (pwd.length >= 8) score++;
    if (hasLower && hasUpper) score++;

    if (score <= 1) return _PasswordStrength.weak;
    if (score == 2) return _PasswordStrength.medium;
    return _PasswordStrength.strong;
  }
}

enum _PasswordStrength { weak, medium, strong }

class _PasswordStrengthIndicator extends StatelessWidget {
  const _PasswordStrengthIndicator({
    required this.strength,
    required this.password,
  });

  final _PasswordStrength strength;
  final String password;

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();

    final color = switch (strength) {
      _PasswordStrength.weak => Colors.red,
      _PasswordStrength.medium => Colors.orange,
      _PasswordStrength.strong => Colors.green,
    };
    final label = switch (strength) {
      _PasswordStrength.weak => 'Faible',
      _PasswordStrength.medium => 'Moyen',
      _PasswordStrength.strong => 'Fort',
    };

    return Row(
      children: [
        Text(
          'Force:$label',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              minHeight: 6,
              value: (strength.index + 1) / 3,
              color: color,
              backgroundColor: color.withOpacity(0.18),
            ),
          ),
        ),
      ],
    );
  }
}
