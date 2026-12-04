import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/primary_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String _rol = 'Operador';
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await context.read<AppState>().register(
          nombre: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passCtrl.text,
          rol: _rol,
        );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        imageAsset: 'assets/images/login_bg.jpeg',
        imageOpacity: 0.5,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const Spacer(),
                    const AppLogo(size: 44),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'Crea tu cuenta',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Empieza a organizar tu campo en minutos.',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 22),
                GlassCard(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
                  color: Colors.black.withValues(alpha: 0.28),
                  borderColor: Colors.white.withValues(alpha: 0.16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _nameCtrl,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(color: Colors.white),
                          decoration: _input('Nombre completo', Icons.person_outline_rounded),
                          validator: (value) => (value == null || value.trim().length < 3)
                              ? 'Escribe tu nombre completo'
                              : null,
                        ),
                        const SizedBox(height: 13),
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(color: Colors.white),
                          decoration: _input('Correo electrónico', Icons.alternate_email_rounded),
                          validator: (value) {
                            if (value == null || !value.contains('@')) {
                              return 'El correo no es válido';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 13),
                        DropdownButtonFormField<String>(
                          initialValue: _rol,
                          dropdownColor: AppTheme.darkSurface,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          decoration: _input('Rol', Icons.badge_outlined),
                          items: const ['Operador', 'Técnico', 'Administrador']
                              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (value) => setState(() => _rol = value ?? 'Operador'),
                        ),
                        const SizedBox(height: 13),
                        TextFormField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(color: Colors.white),
                          decoration: _input('Contraseña', Icons.lock_outline_rounded).copyWith(
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                color: Colors.white60,
                              ),
                            ),
                          ),
                          validator: (value) => (value == null || value.length < 6)
                              ? 'Mínimo 6 caracteres'
                              : null,
                        ),
                        const SizedBox(height: 13),
                        TextFormField(
                          controller: _confirmCtrl,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          style: const TextStyle(color: Colors.white),
                          decoration: _input('Confirmar contraseña', Icons.lock_reset_rounded),
                          validator: (value) => value != _passCtrl.text
                              ? 'Las contraseñas no coinciden'
                              : null,
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _error!,
                            style: const TextStyle(color: Color(0xFFFFB4AB), fontSize: 12.5),
                          ),
                        ],
                        const SizedBox(height: 20),
                        PrimaryButton(
                          label: 'Crear cuenta',
                          icon: Icons.person_add_alt_1_rounded,
                          loading: _loading,
                          onPressed: _loading ? null : _submit,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _input(String label, IconData icon) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60, fontSize: 13),
        prefixIcon: Icon(icon, color: Colors.white54, size: 20),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.08),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.mint, width: 1.6),
        ),
        errorStyle: const TextStyle(color: Color(0xFFFFB4AB), fontSize: 11.5),
      );
}
