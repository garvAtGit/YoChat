import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _isLoading = false;
  String? _error;

  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _handleCtrl = TextEditingController();
  final _displayCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();

  String _mapError(dynamic e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('user-not-found') || msg.contains('wrong-password') || msg.contains('invalid-credential')) {
      return 'Invalid credentials. Please try again.';
    }
    if (msg.contains('email-already-in-use')) {
      return 'Email already registered.';
    }
    if (msg.contains('weak-password')) {
      return 'Password is too weak.';
    }
    if (msg.contains('invalid-email')) {
      return 'Malformed email address.';
    }
    if (msg.contains('network-request-failed')) {
      return 'Connection interrupted. Check your network.';
    }
    return e.toString().replaceAll(RegExp(r'\[.*?\] '), '');
  }

  bool _validate() {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Invalid email format.');
      return false;
    }
    if (pass.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters.');
      return false;
    }
    
    if (!_isLogin) {
      final handle = _handleCtrl.text.trim();
      final name = _displayCtrl.text.trim();
      if (handle.isEmpty || handle.contains(' ')) {
        setState(() => _error = 'Handle cannot have spaces.');
        return false;
      }
      if (name.isEmpty) {
        setState(() => _error = 'Display name required.');
        return false;
      }
    }
    return true;
  }

  Future<void> _submit() async {
    if (!_validate()) return;
    
    setState(() {
      _error = null;
      _isLoading = true;
    });

    try {
      final auth = context.read<AuthProvider>();
      if (_isLogin) {
        await auth.login(_emailCtrl.text.trim(), _passCtrl.text);
      } else {
        await auth.signUp(
          _emailCtrl.text.trim(),
          _passCtrl.text,
          _handleCtrl.text.trim(),
          _displayCtrl.text.trim(),
          _bioCtrl.text.trim(),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = _mapError(e);
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CustomColors>()!;
    
    return Scaffold(
      backgroundColor: colors.bgPrimary,
      body: SafeArea(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colors.bgPrimary,
                colors.accentPrimary.withOpacity(0.15),
              ],
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: colors.bgCard.withOpacity(0.66),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.accentPrimary.withOpacity(0.45)),
                      boxShadow: [
                        BoxShadow(color: colors.accentPrimary.withOpacity(0.18), blurRadius: 20, offset: const Offset(0, 10)),
                      ],
                      gradient: LinearGradient(
                        colors: [colors.bgCard.withOpacity(0.82), colors.bgCard.withOpacity(0.6)],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'YoChat',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: colors.accentPrimary,
                            letterSpacing: -1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Liquid chat for premium minds',
                          style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: colors.bgCard.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: colors.divider.withOpacity(0.3)),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 18, offset: const Offset(0, 10))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _isLogin ? 'Welcome back.' : 'Create your signal identity.',
                          style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 16),
                        if (_error != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              color: colors.accentDanger.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(_error!, style: TextStyle(color: colors.accentDanger, fontSize: 13), textAlign: TextAlign.center),
                          ),
                        if (!_isLogin) ...[
                          _buildLabel('Display Name', colors),
                          _buildTextField(_displayCtrl, colors, 'What should we call you?'),
                          const SizedBox(height: 16),
                          _buildLabel('Handle', colors),
                          _buildTextField(_handleCtrl, colors, '@username'),
                          const SizedBox(height: 16),
                          _buildLabel('Bio (Optional)', colors),
                          _buildTextField(_bioCtrl, colors, 'Tell us about yourself'),
                          const SizedBox(height: 16),
                        ],
                        _buildLabel('Email', colors),
                        _buildTextField(_emailCtrl, colors, 'mail@protocol.com', keyboardType: TextInputType.emailAddress),
                        const SizedBox(height: 16),
                        _buildLabel('Password', colors),
                        _buildTextField(_passCtrl, colors, '********', obscureText: true),
                        const SizedBox(height: 24),

                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.accentPrimary,
                              foregroundColor: colors.bgPrimary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: _isLoading
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : Text(_isLogin ? 'Login' : 'Sign Up', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextButton(
                          onPressed: () {
                            setState(() {
                              _isLogin = !_isLogin;
                              _error = null;
                            });
                          },
                          style: TextButton.styleFrom(foregroundColor: colors.accentPrimary),
                          child: Text(_isLogin ? "Don't have an account? Sign Up" : 'Already have an account? Login'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, CustomColors colors) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: colors.textSecondary, letterSpacing: 1.0),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, CustomColors colors, String hint, {bool obscureText = false, TextInputType? keyboardType}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: colors.bgInput,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.divider),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: TextStyle(color: colors.textPrimary, fontSize: 16),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: TextStyle(color: colors.textSecondary.withOpacity(0.4), fontSize: 14),
          isDense: true,
        ),
      ),
    );
  }
}
