import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/text_styles.dart';
import '../../../shared/widgets/custom_button.dart';
import '../controllers/auth_controller.dart';
import '../widgets/login_form.dart';

/// Login Screen - Main authentication screen
class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late AuthController _authController;

  @override
  void initState() {
    super.initState();
    _authController = AuthController();
  }

  void _navigateToDeviceVerify() {
    Navigator.of(context).pushNamed(AppRoutes.deviceVerify);
  }

  void _quickLogin(UserRole role) async {
    await _authController.quickLogin(role);

    if (_authController.isAuthenticated == false &&
        _authController.state.currentStep.name == 'deviceVerify') {
      _navigateToDeviceVerify();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ChangeNotifierProvider.value(
        value: _authController,
        child: Consumer<AuthController>(
          builder: (context, authController, _) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Logo
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: AppColors.accentGradient,
                          shape: BoxShape.circle,
                          boxShadow: AppColors.softShadow,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.shield,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Title
                    Center(
                      child: Text(
                        AppStrings.loginTitle,
                        style: AppTextStyles.headline,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Subtitle
                    Center(
                      child: Text(
                        AppStrings.loginSubtitle,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Login Form
                    LoginFormWidget(
                      controller: authController,
                      onLoginSuccess: _navigateToDeviceVerify,
                    ),
                    const SizedBox(height: 40),

                    // Divider
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1,
                            color: AppColors.border,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'Quick Login',
                            style: AppTextStyles.caption,
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1,
                            color: AppColors.border,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Quick login buttons
                    CustomButton(
                      label: AppStrings.quickLoginPersonnel,
                      onPressed: () => _quickLogin(UserRole.personnel),
                      useGradient: false,
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      label: AppStrings.quickLoginDependent,
                      onPressed: () => _quickLogin(UserRole.dependent),
                      useGradient: false,
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      label: AppStrings.quickLoginAdmin,
                      onPressed: () => _quickLogin(UserRole.admin),
                      useGradient: false,
                    ),
                  ],
                ),
              ),
            );
            },
          ),
        ),
    );
  }
}
