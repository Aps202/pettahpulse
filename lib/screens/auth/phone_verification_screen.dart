// lib/screens/auth/phone_verification_screen.dart
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:pettah_pulse/constants/colors.dart';
import 'package:pettah_pulse/providers/auth_provider.dart';
import 'package:pettah_pulse/widgets/common/custom_button.dart';
import 'package:pettah_pulse/widgets/common/custom_text_field.dart';

class PhoneVerificationScreen extends StatefulWidget {
  const PhoneVerificationScreen({super.key});

  @override
  State<PhoneVerificationScreen> createState() => _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isResendDisabled = false;
  int _resendSeconds = 60;
  bool _otpSent = false;

  @override
  void initState() {
    super.initState();
    _sendOTP();
  }

  void _sendOTP() async {
    if (!mounted) return;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    String? phoneNumber = authProvider.phoneNumber;
    
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      bool sent = await authProvider.sendPhoneOTP(phoneNumber);
      if (sent && mounted) {
        setState(() => _otpSent = true);
        _startResendTimer();
      }
    }
  }

  void _startResendTimer() {
    _isResendDisabled = true;
    _resendSeconds = 60;
    
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          if (_resendSeconds > 0) {
            _resendSeconds--;
            _startResendTimer();
          } else {
            _isResendDisabled = false;
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final String phoneNumber = authProvider.phoneNumber ?? 'your phone';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Verify Phone',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.phone_android,
                    size: 60,
                    color: AppColors.primary,
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              Text(
                'Verify Your Phone',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              
              if (_otpSent)
                Text(
                  'We have sent a 6-digit code to:',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                )
              else
                Text(
                  'Sending verification code...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              
              const SizedBox(height: 8),
              
              Text(
                phoneNumber,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Error Message
              if (authProvider.error != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.error),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: AppColors.error, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          authProvider.error!,
                          style: TextStyle(
                            color: AppColors.error,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              
              // OTP Input
              CustomTextField(
                controller: _otpController,
                hintText: 'Enter 6-digit code',
                labelText: 'Verification Code',
                prefixIcon: Icons.lock_outline,
                keyboardType: TextInputType.number,
                maxLength: 6, // Now this works
                textInputAction: TextInputAction.done,
              ),
              
              const SizedBox(height: 24),
              
              // Verify Button
              CustomButton(
                text: 'Verify Phone',
                onPressed: authProvider.isLoading ? null : () async {
                  if (_otpController.text.length != 6) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter 6-digit code'),
                        backgroundColor: AppColors.error,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    return;
                  }
                  
                  bool success = await authProvider.verifyPhoneOTP(_otpController.text);
                  if (success && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Phone verified successfully!'),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    
                    if (mounted) {
                      Navigator.pushReplacementNamed(context, '/home');
                    }
                  }
                },
                isLoading: authProvider.isLoading,
              ),
              
              const SizedBox(height: 16),
              
              // Resend Code
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive code? ",
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  GestureDetector(
                    onTap: _isResendDisabled || !_otpSent
                        ? null
                        : () async {
                            String? phoneNumber = authProvider.phoneNumber;
                            if (phoneNumber != null && mounted) {
                              await authProvider.resendOTP(phoneNumber);
                              _startResendTimer();
                            }
                          },
                    child: Text(
                      _isResendDisabled
                          ? 'Resend in $_resendSeconds s'
                          : 'Resend',
                      style: TextStyle(
                        color: (_isResendDisabled || !_otpSent) ? AppColors.textHint : AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }
}