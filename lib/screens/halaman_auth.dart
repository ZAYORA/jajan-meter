import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'onboarding_screen.dart';

class HalamanAuth extends StatefulWidget {
  const HalamanAuth({
    super.key,
    this.sudahLewatOnboarding = false,
    this.initialModeDaftar = false,
  });

  final bool sudahLewatOnboarding;
  final bool initialModeDaftar;

  @override
  State<HalamanAuth> createState() => _HalamanAuthState();
}

class _HalamanAuthState extends State<HalamanAuth> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  late bool _modeDaftar = widget.initialModeDaftar;
  bool _lihatPassword = false;
  late bool _sudahLewatOnboarding = widget.sudahLewatOnboarding;

  static const Color _biru = Color(0xFF1D5EF5);
  static const Color _navy = Color(0xFF162436);
  static const Color _muted = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();

    final berhasil = _modeDaftar
        ? await authProvider.daftar(
            _nama.text.trim(),
            _email.text.trim(),
            _password.text,
          )
        : await authProvider.masuk(_email.text.trim(), _password.text);

    if (!mounted) return;

    if (berhasil) {
      return;
    }

    final pesan = authProvider.error;
    if (pesan != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<void> _lupaPassword() async {
    final email = _email.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan email terlebih dahulu.')),
      );
      return;
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Format email tidak valid.')),
      );
      return;
    }

    final berhasil = await context.read<AuthProvider>().lupaKataSandi(email);
    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          berhasil
              ? authProvider.success ?? 'Email reset berhasil dikirim.'
              : authProvider.error ?? 'Gagal mengirim email reset.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _ubahMode() async {
    if (!_modeDaftar && !_sudahLewatOnboarding) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (routeContext) => OnboardingScreen(
            onFinished: () {
              Navigator.of(routeContext).pop();
            },
          ),
        ),
      );
      if (!mounted) return;
      _sudahLewatOnboarding = true;
    }

    setState(() {
      _modeDaftar = !_modeDaftar;
      _lihatPassword = false;
    });
    context.read<AuthProvider>().resetPesan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _logoHeader(),
                  const SizedBox(height: 28),
                  Text(
                    _modeDaftar ? 'Daftar Akun Baru' : 'Selamat Datang!',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: _navy,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _modeDaftar
                        ? 'Mulai langkah kecil, atur jajan lebih baik.'
                        : 'Yuk, lanjutkan kebiasaan baikmu hari ini.',
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: _muted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_modeDaftar) ...[
                          _label('Nama'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _nama,
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              if (_modeDaftar &&
                                  (value == null || value.trim().isEmpty)) {
                                return 'Nama tidak boleh kosong';
                              }
                              if (value != null && value.trim().length > 30) {
                                return 'Nama maksimal 30 karakter';
                              }
                              return null;
                            },
                            decoration: _inputDecoration(
                              hint: 'Nama lengkapmu',
                              suffix: const Icon(
                                Icons.person_outline,
                                color: _muted,
                                size: 21,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
                        _label('Email'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          decoration: _inputDecoration(
                            hint: 'nama@email.com',
                            suffix: const Icon(
                              Icons.mail_outline_rounded,
                              color: _muted,
                              size: 21,
                            ),
                          ),
                          validator: (value) {
                            final email = value?.trim() ?? '';
                            if (email.isEmpty) {
                              return 'Email wajib diisi.';
                            }
                            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(email)) {
                              return 'Format email tidak valid.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        _label('Password'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _password,
                          obscureText: !_lihatPassword,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: _inputDecoration(
                            hint: _modeDaftar
                                ? 'Minimal 6 karakter'
                                : 'Masukkan password',
                            suffix: IconButton(
                              onPressed: () => setState(
                                () => _lihatPassword = !_lihatPassword,
                              ),
                              icon: Icon(
                                _lihatPassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: _muted,
                                size: 21,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password wajib diisi.';
                            }
                            if (value.length < 6) {
                              return 'Minimal 6 karakter.';
                            }
                            return null;
                          },
                        ),
                        if (!_modeDaftar) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _lupaPassword,
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                              ),
                              child: const Text(
                                'Lupa password?',
                                style: TextStyle(
                                  color: _biru,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ] else ...[
                          const SizedBox(height: 14),
                          const Text(
                            'Dengan mendaftar, kamu menyetujui Syarat & Ketentuan dan Kebijakan Privasi kami.',
                            style: TextStyle(
                              fontSize: 12,
                              color: _muted,
                              height: 1.4,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        Consumer<AuthProvider>(
                          builder: (context, auth, _) => SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: auth.loading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _biru,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: _biru.withValues(
                                  alpha: 0.6,
                                ),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: auth.loading
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.arrow_forward,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          _modeDaftar ? 'Daftar' : 'Masuk',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          _modeDaftar
                              ? 'Sudah punya akun? '
                              : 'Belum punya akun? ',
                          style: const TextStyle(color: _muted, fontSize: 13),
                        ),
                        TextButton(
                          onPressed: _ubahMode,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            _modeDaftar ? 'Masuk' : 'Daftar sekarang',
                            style: const TextStyle(
                              color: _biru,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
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

  Widget _logoHeader() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _biru,
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Icon(
            Icons.speed_rounded,
            color: Color(0xFFFFD43B),
            size: 24,
          ),
        ),
        const SizedBox(width: 10),
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
            children: [
              TextSpan(
                text: 'Jajan ',
                style: TextStyle(color: _biru),
              ),
              TextSpan(
                text: 'Meter',
                style: TextStyle(color: _navy),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _label(String teks) {
    return Text(
      teks,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 13.5,
        color: _navy,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required Widget suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _biru, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }
}
