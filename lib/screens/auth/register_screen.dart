// lib/screens/auth/register_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pettah_pulse/constants/colors.dart';
import 'package:pettah_pulse/widgets/common/custom_text_field.dart';
import 'package:pettah_pulse/widgets/common/custom_button.dart';
import 'package:pettah_pulse/providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  String _accountType = 'regular';
  bool _agreeToTerms = false;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Create Account',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Join Pettah Pulse today',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              
              // Full Name
              CustomTextField(
                controller: _nameController,
                hintText: 'Enter your full name',
                labelText: 'Full Name',
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: 16),
              
              // Username
              CustomTextField(
                controller: _usernameController,
                hintText: 'Choose a username',
                labelText: 'Username',
                prefixIcon: Icons.alternate_email,
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 16),
              
              // Email
              CustomTextField(
                controller: _emailController,
                hintText: 'Enter your email',
                labelText: 'Email Address',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              
              // Phone Number (with country code)
              CustomTextField(
                controller: _phoneController,
                hintText: '+94XXXXXXXXX',
                labelText: 'Phone Number (with country code)',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              
              // Account Type
              Text(
                'Account Type',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.borderColor),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    RadioListTile<String>(
                      title: Text(
                        'Regular User',
                        style: TextStyle(fontSize: 14),
                      ),
                      value: 'regular',
                      groupValue: _accountType,
                      activeColor: AppColors.primary,
                      onChanged: (String? value) {
                        setState(() {
                          _accountType = value!;
                        });
                      },
                    ),
                    RadioListTile<String>(
                      title: Text(
                        'Shop Owner',
                        style: TextStyle(fontSize: 14),
                      ),
                      value: 'shopOwner',
                      groupValue: _accountType,
                      activeColor: AppColors.primary,
                      onChanged: (String? value) {
                        setState(() {
                          _accountType = value!;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Password
              CustomTextField(
                controller: _passwordController,
                hintText: 'Create a password',
                labelText: 'Password',
                prefixIcon: Icons.lock_outline,
                obscureText: true,
                suffixIcon: Icons.visibility_outlined,
              ),
              const SizedBox(height: 16),
              
              // Confirm Password
              CustomTextField(
                controller: _confirmPasswordController,
                hintText: 'Confirm your password',
                labelText: 'Confirm Password',
                prefixIcon: Icons.lock_outline,
                obscureText: true,
                suffixIcon: Icons.visibility_outlined,
              ),
              const SizedBox(height: 8),
              
              // Terms and Conditions
              Row(
                children: [
                  Checkbox(
                    value: _agreeToTerms,
                    onChanged: (value) {
                      setState(() {
                        _agreeToTerms = value ?? false;
                      });
                    },
                    activeColor: AppColors.primary,
                  ),
                  Expanded(
                    child: Text(
                      'I agree to the Terms of Service and Privacy Policy',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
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
              
              // Register Button
              CustomButton(
                text: 'Create Account',
                onPressed: (_agreeToTerms && !_isLoading) 
                    ? () async {
                        // Validation
                        if (_nameController.text.isEmpty) {
                          _showError('Please enter your full name');
                          return;
                        }
                        if (_usernameController.text.isEmpty) {
                          _showError('Please choose a username');
                          return;
                        }
                        if (_usernameController.text.length < 3) {
                          _showError('Username must be at least 3 characters');
                          return;
                        }
                        if (_emailController.text.isEmpty) {
                          _showError('Please enter your email');
                          return;
                        }
                        if (!_emailController.text.contains('@')) {
                          _showError('Please enter a valid email');
                          return;
                        }
                        if (_phoneController.text.isEmpty) {
                          _showError('Please enter your phone number');
                          return;
                        }
                        if (_passwordController.text.isEmpty) {
                          _showError('Please enter a password');
                          return;
                        }
                        if (_passwordController.text.length < 6) {
                          _showError('Password must be at least 6 characters');
                          return;
                        }
                        if (_passwordController.text != _confirmPasswordController.text) {
                          _showError('Passwords do not match');
                          return;
                        }
                        
                        setState(() => _isLoading = true);
                        
                        // This saves username to both Firebase Auth and Firestore
                        bool success = await authProvider.register(
                          name: _nameController.text.trim(),
                          username: _usernameController.text.trim().toLowerCase(),
                          email: _emailController.text.trim().toLowerCase(),
                          password: _passwordController.text,
                          phone: _phoneController.text.trim(),
                          accountType: _accountType,
                        );
                        
                        setState(() => _isLoading = false);
                        
                        if (success && mounted) {
                          // Show success message
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Account created! Please verify your email.'),
                              backgroundColor: Colors.green,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          
                          // Navigate to email verification
                          Navigator.pushReplacementNamed(context, '/email-verification');
                        }
                      } 
                    : null,
                isLoading: _isLoading,
              ),
              
              const SizedBox(height: 16),
              
              // Login Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Already have an account? ",
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                    child: Text(
                      'Login',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}