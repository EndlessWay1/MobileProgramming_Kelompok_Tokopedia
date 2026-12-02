import 'package:aplikasi_tokped/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/secure_storage.dart';
import '../widgets/custom_text_field.dart';

class RegisterPage extends StatefulWidget {
  final VoidCallback? onRegisterSuccess;

  const RegisterPage({super.key, this.onRegisterSuccess});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  var namaC = TextEditingController();
  var emailC = TextEditingController();
  var passC = TextEditingController();
  var alamatC = TextEditingController();

  bool sembunyiPass = true;
  bool loading = false;
  String errorText = '';

  @override
  void dispose() {
    namaC.dispose();
    emailC.dispose();
    passC.dispose();
    alamatC.dispose();
    super.dispose();
  }

  void daftar() async {
    var nama = namaC.text.trim();
    var email = emailC.text.trim();
    var pass = passC.text;
    var alamat = alamatC.text.trim();

    // cek satu-satu input user
    if (nama == '') {
      setState(() {
        errorText = 'Username tidak boleh kosong';
      });
      return;
    }
    if (email == '') {
      setState(() {
        errorText = 'Email tidak boleh kosong';
      });
      return;
    }
    if (!email.contains('@')) {
      setState(() {
        errorText = 'Format email tidak valid';
      });
      return;
    }
    if (pass == '') {
      setState(() {
        errorText = 'Password tidak boleh kosong';
      });
      return;
    }
    if (pass.length < 6) {
      setState(() {
        errorText = 'Password minimal 6 karakter';
      });
      return;
    }
    if (alamat == '') {
      setState(() {
        errorText = 'Alamat pengiriman tidak boleh kosong';
      });
      return;
    }

    setState(() {
      errorText = '';
      loading = true;
    });

    await ProfileStorage.saveProfile(
      username: nama,
      email: email,
      password: pass,
      location: alamat,
    );

    if (!mounted) return;
    setState(() {
      loading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Registrasi berhasil!'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );

    if (widget.onRegisterSuccess != null) {
      widget.onRegisterSuccess!();
    } else {
      Navigator.pop(context);
    }
  }

  // header hijau gradasi
  Widget _buildHeader() {
    // tombol back hanya muncul kalau halaman ini dibuka dari halaman lain
    final canPop = Navigator.canPop(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.of(context).padding.top + 8,
        20,
        34,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.deepGreen, AppColors.primaryGreen],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: canPop
                ? IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                    ),
                  )
                : const SizedBox(height: 48),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.25),
            ),
            child: const CircleAvatar(
              radius: 34,
              backgroundColor: AppColors.softMint,
              child: Icon(
                Icons.person_add_alt_1_rounded,
                size: 34,
                color: AppColors.deepGreen,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Daftar Akun',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Silakan registrasi akun untuk melanjutkan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBox() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF5C6C2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 18, color: Color(0xFFE53935)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              errorText,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFFB3261E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.paleMint,
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            children: [
              _buildHeader(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.deepGreen.withValues(alpha: 0.07),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      CustomTextField(
                        controller: namaC,
                        hint: 'Username',
                        icon: Icons.person_outline_rounded,
                        action: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: emailC,
                        hint: 'Email',
                        icon: Icons.email_outlined,
                        type: TextInputType.emailAddress,
                        action: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: passC,
                        hint: 'Password',
                        icon: Icons.lock_outline_rounded,
                        isPassword: sembunyiPass,
                        action: TextInputAction.next,
                        suffix: IconButton(
                          icon: Icon(
                            sembunyiPass
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.deepGreen,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              sembunyiPass = !sembunyiPass;
                            });
                          },
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(top: 6, left: 4),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Minimal 6 karakter',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.mutedText,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: alamatC,
                        hint: 'Alamat (cth: Jl. Pegangsaan Dua No. 77, Jakarta)',
                        icon: Icons.location_on_outlined,
                        type: TextInputType.streetAddress,
                        maxLines: 3,
                      ),

                      if (errorText != '') _buildErrorBox(),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: loading ? null : daftar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.primaryGreen
                                .withValues(alpha: 0.6),
                            disabledForegroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: loading
                              ? const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Menyimpan...',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                )
                              : const Text(
                                  'Lanjutkan',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 14,
                      color: AppColors.mutedText,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Datamu disimpan aman di perangkat ini',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedText,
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
}