import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../layouts/main_layout.dart';
import 'login_screen.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.isDarkMode,
    required this.locale,
    required this.onThemeModeChanged,
    required this.onLocaleChanged,
    this.phoneNumber = '',
  });

  final bool isDarkMode;
  final Locale locale;
  final ValueChanged<bool> onThemeModeChanged;
  final ValueChanged<Locale> onLocaleChanged;
  final String phoneNumber;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int _codeLength = 6;
  final List<TextEditingController> _controllers = List.generate(
    _codeLength,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    _codeLength,
    (_) => FocusNode(),
  );
  Timer? _timer;
  int _resendSeconds = 30;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _resendSeconds = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds == 0) {
        timer.cancel();
        return;
      }
      setState(() => _resendSeconds -= 1);
    });
  }

  String get _code => _controllers.map((controller) => controller.text).join();

  void _verifyCode() {
    if (_code.length != _codeLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the 6-digit code')),
      );
      return;
    }

    setState(() => _isVerifying = true);
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MainLayout(
            isDarkMode: widget.isDarkMode,
            locale: widget.locale,
            onThemeModeChanged: widget.onThemeModeChanged,
            onLocaleChanged: widget.onLocaleChanged,
          ),
        ),
      );
    });
  }

  void _openLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => LoginScreen(
          isDarkMode: widget.isDarkMode,
          locale: widget.locale,
          onThemeModeChanged: widget.onThemeModeChanged,
          onLocaleChanged: widget.onLocaleChanged,
        ),
      ),
    );
  }

  List<Widget> _buildOtpFields() {
    final fields = <Widget>[];
    for (var index = 0; index < _codeLength; index++) {
      fields.add(
        Expanded(
          child: SizedBox(
            height: 56,
            child: TextField(
              controller: _controllers[index],
              focusNode: _focusNodes[index],
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              maxLength: 1,
              showCursor: false,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4E4A55),
              ),
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: const Color(0xFFF7F7FA),
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF716EE8),
                    width: 1.4,
                  ),
                ),
              ),
              onChanged: (value) {
                if (value.isNotEmpty && index < _codeLength - 1) {
                  _focusNodes[index + 1].requestFocus();
                } else if (value.isEmpty && index > 0) {
                  _focusNodes[index - 1].requestFocus();
                }
              },
              onSubmitted: (_) => _verifyCode(),
            ),
          ),
        ),
      );
      if (index < _codeLength - 1) {
        fields.add(const SizedBox(width: 8));
      }
    }
    return fields;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEEE8F8), Color(0xFFDDE1F5), Color(0xFFE4E7FA)],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              right: -size.width * 0.22,
              top: size.height * 0.02,
              child: Container(
                width: size.width * 0.72,
                height: size.width * 0.72,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x206365E8),
                ),
              ),
            ),
            Positioned(
              left: -size.width * 0.18,
              bottom: -size.height * 0.04,
              child: Container(
                width: size.width * 0.58,
                height: size.width * 0.58,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x1A7A66D8),
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 430),
                  padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF314047).withValues(alpha: 0.12),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFC65BCB), Color(0xFFA848C3)],
                          ),
                        ),
                        child: const Icon(
                          Icons.lock_outline,
                          size: 34,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Verify OTP',
                        style: TextStyle(
                          fontSize: 24,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF4A3A58),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.phoneNumber.isEmpty
                            ? 'Enter the code sent to your phone'
                            : 'Enter the code sent to ${widget.phoneNumber}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF74717D),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Row(children: _buildOtpFields()),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isVerifying ? null : _verifyCode,
                          style: ElevatedButton.styleFrom(
                            elevation: 5,
                            shadowColor: const Color(0xFF5558C8)
                                .withValues(alpha: 0.35),
                            backgroundColor: const Color(0xFF5959C9),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color(0xFF9A9BCF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isVerifying
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Verify',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Didn't receive the code? ",
                            style: TextStyle(
                              color: Color(0xFF74717D),
                              fontSize: 13,
                            ),
                          ),
                          GestureDetector(
                            onTap: _resendSeconds == 0 ? _startTimer : null,
                            child: Text(
                              _resendSeconds == 0
                                  ? 'Resend'
                                  : 'Resend in 0:${_resendSeconds.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                color: _resendSeconds == 0
                                    ? const Color(0xFF716EE8)
                                    : const Color(0xFFAAA7B2),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _openLogin,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF716EE8),
                        ),
                        child: const Text('Back to login'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
