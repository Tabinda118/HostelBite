
import 'package:flutter/material.dart';
import 'package:hostel_bite/utils/app_colors.dart';
import 'package:hostel_bite/widgets/custom_text_field.dart';
import 'package:hostel_bite/widgets/custom_button.dart';
import 'package:flutter/gestures.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hostel_bite/blocs/auth_bloc/auth_bloc.dart';
import 'package:hostel_bite/blocs/auth_bloc/auth_event.dart';

import 'package:hostel_bite/blocs/auth_bloc/auth_state.dart';
import 'package:hostel_bite/screens/customer/customer_home_screen.dart';
import 'package:hostel_bite/screens/chef/chef_dashboard_screen.dart';



class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool isAgreed = false;
  String selectedRole = 'Customer';


  String? nameError;
  String? emailError;
  String? phoneError;
  String? kitchenAreaError;
  String? passwordError;
  String? confirmPasswordError;
  String? termsError;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _kitchenAreaController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
  TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _kitchenAreaController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _validateForm() {
    setState(() {
      nameError = _nameController.text.trim().isEmpty
          ? 'Name is required'
          : _nameController.text.trim().length < 3
          ? 'Name must be at least 3 characters'
          : null;

      String email = _emailController.text.trim();
      emailError = email.isEmpty
          ? 'Email is required'
          : !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)
          ? 'Enter a valid email'
          : null;

      String phone = _phoneController.text.trim();
      phoneError = phone.isEmpty
          ? 'Phone number is required'
          : !RegExp(r'^(03[0-9]{9}|\+923[0-9]{9})$').hasMatch(phone)
          ? 'Enter valid Pakistani phone'
          : null;

      kitchenAreaError = selectedRole == 'Home Chef' &&
          _kitchenAreaController.text.trim().isEmpty
          ? 'Kitchen Area is required'
          : null;

      String password = _passwordController.text;
      passwordError = password.isEmpty
          ? 'Password is required'
          : password.length < 6
          ? 'Minimum 6 characters'
          : null;

      String confirmPassword = _confirmPasswordController.text;
      confirmPasswordError = confirmPassword.isEmpty
          ? 'Please confirm your password'
          : confirmPassword != password
          ? 'Passwords do not match'
          : null;

      termsError = isAgreed ? null : 'Please agree to Terms & Privacy Policy';
    });

    if (nameError != null ||
        emailError != null ||
        phoneError != null ||
        kitchenAreaError != null ||
        passwordError != null ||
        confirmPasswordError != null ||
        termsError != null) {
      return;
    }

    final role = selectedRole == 'Home Chef' ? 'chef' : 'customer';

    context.read<AuthBloc>().add(
      RegisterRequested(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        phone: _phoneController.text.trim(),
        role: role,
        serviceArea: selectedRole == 'Home Chef'
            ? _kitchenAreaController.text.trim()
            : '',
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
      if (state is AuthSuccess) {
        if (state.role == 'chef') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const ChefDashboardScreen(),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const CustomerHomeScreen(),
            ),
          );
        }
      }

      if (state is AuthError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.message),
            backgroundColor: Colors.red,
          ),
        );
      }
    },
    child: Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brown,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Center(
                child: const Text(
                  'Join HostelBite & Tiffin Share',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.grey,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'I am a...',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brown,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildRoleCard(
                      emoji: '🧑‍🎓',
                      title: 'Customer',
                      subtitle: 'Order meals',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildRoleCard(
                      emoji: '👩‍🍳',
                      title: 'Home Chef',
                      subtitle: 'Sell meals',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              CustomTextField(
                label: 'Full Name',
                hint: 'e.g. Ali Ahmad',
                prefixIcon: Icons.person_outline,
                controller: _nameController,
                errorText: nameError,
              ),

              const SizedBox(height: 16),

              CustomTextField(
                label: 'Email Address',
                hint: 'you@gmail.com',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                controller: _emailController,
                errorText: emailError,
              ),

              const SizedBox(height: 16),

              CustomTextField(
                label: 'Phone Number',
                hint: '+92 3XXXXXXXXX',
                prefixIcon: Icons.phone_android,
                keyboardType: TextInputType.phone,
                controller: _phoneController,
                errorText: phoneError,
              ),

              if (selectedRole == 'Home Chef') ...[
                const SizedBox(height: 16),

                CustomTextField(
                  label: 'Kitchen Area',
                  hint: 'e.g. Model Town, Lahore',
                  prefixIcon: Icons.location_on_outlined,
                  controller: _kitchenAreaController,
                  errorText: kitchenAreaError,
                ),
              ],

              const SizedBox(height: 16),

              CustomTextField(
                label: 'Password',
                hint: 'Minimum 6 characters',
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                controller: _passwordController,
                errorText: passwordError,
              ),

              const SizedBox(height: 16),

              CustomTextField(
                label: 'Confirm Password',
                hint: 'Re-enter your password',
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                controller: _confirmPasswordController,
                errorText: confirmPasswordError,
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  Checkbox(
                    value: isAgreed,
                    onChanged: (value) {
                      setState(() {
                        isAgreed = value ?? false;
                      });
                    },
                    activeColor: AppColors.orange,
                  ),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.grey,
                        ),
                        children: [
                          const TextSpan(text: 'I agree to the '),
                          const TextSpan(
                            text: 'Terms',
                            style: TextStyle(color: AppColors.orange, fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(text: ' and '),
                          const TextSpan(
                            text: 'Privacy Policy',
                            style: TextStyle(color: AppColors.orange,fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),


              if (termsError != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12, top: 4),
                  child: Text(
                    termsError!,
                    style: const TextStyle(
                      color: AppColors.orange,
                      fontSize: 12,
                    ),
                  ),
                ),

              const SizedBox(height: 25),


              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state){
                  return CustomButton(
                    text: 'Create Account',
                    isLoading: state is AuthLoading,
                    onPressed: _validateForm,
                  );
                }
              ),

              const SizedBox(height: 20),

              Center(
                child: Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Already have an account? ',
                        style: TextStyle(
                          color: AppColors.grey,
                          fontSize: 14,
                        ),
                      ),
                      TextSpan(
                        text: 'Log In',
                        style: const TextStyle(
                          color: AppColors.orange,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            Navigator.pop(context);
                          },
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

  Widget _buildRoleCard({
    required String emoji,
    required String title,
    required String subtitle,
  }) {
    bool isSelected = selectedRole == title;

    return InkWell(
      onTap: () {
        setState(() {
          selectedRole = title;

          if (title != 'Home Chef') {
            kitchenAreaError = null;
          }
        });
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? AppColors.orange : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  emoji,
                  style: const TextStyle(fontSize: 25),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.orange,
                    size: 20,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.brown,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
