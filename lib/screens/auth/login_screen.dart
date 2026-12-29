import 'package:flutter/material.dart';
import 'package:hostel_bite/screens/auth/forgot_password_screen.dart';
import 'package:hostel_bite/utils/app_colors.dart';
import 'package:hostel_bite/widgets/custom_text_field.dart';
import '../../widgets/custom_button.dart';
import 'package:hostel_bite/screens/auth/register_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hostel_bite/blocs/auth_bloc/auth_bloc.dart';
import 'package:hostel_bite/blocs/auth_bloc/auth_event.dart';

import 'package:hostel_bite/blocs/auth_bloc/auth_state.dart';
import 'package:hostel_bite/screens/customer/customer_home_screen.dart';
import 'package:hostel_bite/screens/chef/chef_dashboard_screen.dart';

class LoginScreen extends StatefulWidget{
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String selectedRole = 'Customer';
  bool rememberMe = false;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();


  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),

                  //App ka logo
                  Center(
                    child: Image.asset('assets/images/logoimg.png',
                      height: 110,
                      width: 110,
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 12,),

                  //App Name

                  Center(
                    child: Text("Welcome Back 👋",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brown,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8,),

                  //Subtitle
                  Center(
                    child: Text(
                      "Log in to continue ordering fresh homemade meals",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.brown,
                      ),
                    ),
                  ),

                  const SizedBox(height: 28,),


                  // Role Selection
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              selectedRole = 'Customer';
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: selectedRole == 'Customer'
                                ? AppColors.orange
                                : AppColors.white,
                            foregroundColor: selectedRole == 'Customer'
                                ? AppColors.white
                                : AppColors.brown,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: AppColors.orange),
                            ),
                          ),
                          child: const Text('🧑‍🎓 Customer'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              selectedRole = 'Home Chef';
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: selectedRole == 'Home Chef'
                                ? AppColors.orange
                                : AppColors.white,
                            foregroundColor: selectedRole == 'Home Chef'
                                ? AppColors.white
                                : AppColors.brown,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: AppColors.orange),
                            ),
                          ),
                          child: const Text('👩‍🍳 Home Chef'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  //Email field
                  CustomTextField(
                    controller: _emailController,
                    label: "Email Address",
                    hint: "Enter your email",
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 20,),

                  //Password Field
                  CustomTextField(
                    controller: _passwordController,
                    label: "Password",
                    hint: "Enter your password",
                    prefixIcon: Icons.lock_outlined,
                    isPassword: true,
                  ),

                  const SizedBox(height: 8),

                  // Remember Me + Forgot Password
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: rememberMe,
                            onChanged: (value) {
                              setState(() {
                                rememberMe = value ?? false;
                              });
                            },
                            activeColor: AppColors.orange,
                          ),
                          const Text("Remember Me"),
                        ],
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ForgotPasswordScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          "Forgot Password?",
                          style: TextStyle(
                            color: AppColors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  //Login Button code
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      return CustomButton(
                        text: 'Login',
                        isLoading: state is AuthLoading,
                        onPressed: () {
                          context.read<AuthBloc>().add(
                            LoginRequested(
                              email: _emailController.text.trim(),
                              password: _passwordController.text.trim(),
                              role: selectedRole,
                            ),
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account?",
                        style: TextStyle(
                          color: AppColors.grey,
                          fontSize: 14,
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterScreen(),
                            ),
                          );
                        },

                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Sign Up",
                              style: TextStyle(
                                color: AppColors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward,
                              color: AppColors.orange,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
      ),

    ),
    );
  }
}