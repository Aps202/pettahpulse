import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pettah_pulse/constants/colors.dart';
import 'package:pettah_pulse/providers/auth_provider.dart';
import 'package:pettah_pulse/widgets/common/custom_text_field.dart';
import 'package:pettah_pulse/widgets/common/custom_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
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
              Text('Welcome Back', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Text('Login with your username or email', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(height: 32),
              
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
                      Expanded(child: Text(authProvider.error!, style: TextStyle(color: AppColors.error, fontSize: 12))),
                      IconButton(
                        icon: Icon(Icons.close, color: AppColors.error, size: 16),
                        onPressed: () => authProvider.clearError(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
              
              CustomTextField(
                controller: _usernameController,
                hintText: 'Enter your username or email',
                labelText: 'Username / Email',
                prefixIcon: Icons.person_outline,
                onChanged: (value) { if (authProvider.error != null) authProvider.clearError(); },
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                controller: _passwordController,
                hintText: 'Enter your password',
                labelText: 'Password',
                prefixIcon: Icons.lock_outline,
                obscureText: _obscurePassword,
                suffixIcon: _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                onSuffixIconPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                onChanged: (value) { if (authProvider.error != null) authProvider.clearError(); },
              ),
              const SizedBox(height: 8),
              
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/forgot-password'),
                  child: Text('Forgot Password?', style: TextStyle(color: AppColors.primary)),
                ),
              ),
              const SizedBox(height: 24),
              
              CustomButton(
                text: 'Login',
                onPressed: (_isLoading || authProvider.isLoading) ? null : () async {
                  final username = _usernameController.text.trim();
                  final password = _passwordController.text;
                  if (username.isEmpty) { _showError('Please enter your username or email'); return; }
                  if (password.isEmpty) { _showError('Please enter your password'); return; }
                  
                  setState(() => _isLoading = true);
                  bool success = await authProvider.login(username, password);
                  setState(() => _isLoading = false);
                  
                  if (success && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Welcome back, ${authProvider.userName}!'),
                      backgroundColor: Colors.green,
                    ));
                    if (authProvider.isAdmin) {
                      Navigator.pushReplacementNamed(context, '/admin');
                    } else if (authProvider.isShopOwner) {
                      Navigator.pushReplacementNamed(context, '/shop-owner');
                    } else {
                      Navigator.pushReplacementNamed(context, '/home');
                    }
                  }
                },
                isLoading: _isLoading || authProvider.isLoading,
              ),
              
              const SizedBox(height: 16),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: (_isLoading || authProvider.isLoading) ? null : () async {
                    setState(() => _isLoading = true);
                    bool success = await authProvider.signInAnonymously();
                    setState(() => _isLoading = false);
                    if (success && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Continuing as Guest'),
                        backgroundColor: Colors.orange,
                      ));
                      Navigator.pushReplacementNamed(context, '/home');
                    }
                  },
                  child: Text('Continue as Guest', style: TextStyle(color: AppColors.primary)),
                ),
              ),
              
              const SizedBox(height: 16),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an account? ", style: TextStyle(color: AppColors.textSecondary)),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacementNamed(context, '/register'),
                    child: Text('Sign Up', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: AppColors.error,
    ));
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}