import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/network/api_client.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _code;
  bool _loading = false;

  Future<void> _sendCode() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final res = await ApiClient.instance.dio.post('/auth/forgot-password', data: {'email': _emailCtrl.text.trim()});
      final data = res.data['data'];
      if (data != null && data['code'] != null) {
        setState(() => _code = data['code'] as String);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kode reset dikirim'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating));
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lupa Password')),
      body: _code == null ? _buildEmail() : _buildReset(),
    );
  }

  Widget _buildEmail() => Padding(padding: const EdgeInsets.all(24), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const SizedBox(height: 40),
    Icon(Icons.lock_outline, size: 56, color: AppColors.primary.withAlpha(100)),
    const SizedBox(height: 20),
    Text('Reset Password', style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary), textAlign: TextAlign.center),
    const SizedBox(height: 8),
    const Text('Masukkan email kamu untuk menerima kode reset.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
    const SizedBox(height: 32),
    TextFormField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email'), validator: (v) => v?.contains('@') == true ? null : 'Email tidak valid'),
    const SizedBox(height: 24),
    FilledButton(onPressed: _loading ? null : _sendCode, child: _loading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Kirim Kode')),
  ])));

  Widget _buildReset() {
    final codeCtrl = TextEditingController(text: _code);
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    return Padding(padding: const EdgeInsets.all(24), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 40),
      Icon(Icons.mark_email_read_outlined, size: 56, color: AppColors.success),
      const SizedBox(height: 20),
      const Text('Kode Reset:', style: TextStyle(fontSize: 14, color: AppColors.textSecondary), textAlign: TextAlign.center),
      const SizedBox(height: 8),
      Text(_code!, style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 6), textAlign: TextAlign.center),
      const SizedBox(height: 24),
      TextFormField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Kode Reset'), validator: (v) => v?.isEmpty == true ? 'Masukkan kode' : null),
      const SizedBox(height: 12),
      TextFormField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password Baru'), validator: (v) => v != null && v.length >= 8 ? null : 'Min 8 karakter'),
      const SizedBox(height: 12),
      TextFormField(controller: confirmCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Konfirmasi'), validator: (v) => v == passCtrl.text ? null : 'Tidak cocok'),
      const SizedBox(height: 24),
      FilledButton(onPressed: () async {
        if (!_formKey.currentState!.validate()) return;
        try {
          await ApiClient.instance.dio.post('/auth/reset-password', data: {'code': codeCtrl.text, 'newPassword': passCtrl.text});
          if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password direset!'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating)); context.go('/login'); }
        } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kode salah atau expired'), backgroundColor: AppColors.danger, behavior: SnackBarBehavior.floating)); }
      }, child: const Text('Reset Password')),
    ])));
  }
}
