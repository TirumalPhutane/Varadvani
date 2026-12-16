import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_svg/svg.dart';
import 'package:varadvani/core/extensions/extension.dart';
import 'package:varadvani/core/resources/params/auth/sign_in_params.dart';
import 'package:varadvani/core/routes/app_routes.dart';
import 'package:varadvani/l10n/app_localizations.dart';
import 'package:varadvani/presentation/providers/auth/sign_in_provider.dart';
import 'package:varadvani/presentation/widgets/custom_button.dart';
import 'package:varadvani/presentation/widgets/loader_dialog.dart';
import 'package:varadvani/presentation/widgets/snackbar_helper.dart';
import 'package:varadvani/presentation/widgets/text_fields/custom_text_field.dart';
import 'package:varadvani/presentation/widgets/text_fields/mobile_text_field.dart';
import 'package:varadvani/theme/color_code.dart';

final passwordVisibilityProvider = StateProvider<bool>((ref) => false);

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  CountryCode _selectedCountryCode = CountryCode(dialCode: '+91', code: 'IN');

  @override
  void dispose() {
    _mobileController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool validateFields() {
    final mobileNumber = _mobileController.text.trim();
    final password = _passwordController.text.trim();

    if (mobileNumber.isEmpty) {
      SnackbarHelper.show(
        context: context,
        message: AppLocalizations.of(context)!.empty_mobile,
      );
      return false;
    }

    if (!RegExp(r'^[0-9]{10}$').hasMatch(mobileNumber)) {
      SnackbarHelper.show(
        context: context,
        message: AppLocalizations.of(context)!.mobile_validation,
      );
      return false;
    }

    if (password.isEmpty) {
      SnackbarHelper.show(
        context: context,
        message: AppLocalizations.of(context)!.empty_password,
      );
      return false;
    }

    if (password.length < 6) {
      SnackbarHelper.show(
        context: context,
        message: AppLocalizations.of(context)!.password_validation,
      );
      return false;
    }

    return true;
  }

  void _onSignIn() {
    FocusScope.of(context).unfocus();
    if (!validateFields()) return;

    ref
        .read(signInProvider.notifier)
        .signIn(
          SignInParams(
            phoneNumber: _mobileController.text.trim(),
            password: _passwordController.text.trim(),
            countryCode: _selectedCountryCode.dialCode ?? '+91',
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final signInState = ref.watch(signInProvider);

    ref.listen<SignInState>(signInProvider, (previous, next) {
      if (next.isLoading) {
        LoaderDialog.show(
          context,
          message: AppLocalizations.of(context)!.signing_in,
        );
      }
      if (next.error != null && previous?.isLoading == true) {
        final message = next.validationErrors.isNotEmpty
            ? next.validationErrors.join('\n')
            : next.error!;
        SnackbarHelper.show(context: context, message: message);
        LoaderDialog.hide(context);
      }
      if (next.data != null && previous?.isLoading == true) {
        SnackbarHelper.show(context: context, message: context.l10n.signed_in);
        LoaderDialog.hide(context);
        if (next.data!.success) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.mainScreen,
            (_) => false,
          );
        }
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) => SystemNavigator.pop(),
      child: Scaffold(
        bottomNavigationBar: SafeArea(
          child: Container(
            color: context.theme.cardColor,
            child: Padding(
              padding: const EdgeInsets.only(
                right: 20,
                left: 20,
                bottom: 15,
                top: 10,
              ),
              child: Column(
                spacing: 15,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomButton(
                    onPressed: signInState.isLoading ? null : _onSignIn,
                    title: AppLocalizations.of(context)!.do_sign_in,
                  ),
                  CustomButton(
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.signUpScreen,
                      (_) => false,
                    ),
                    title: AppLocalizations.of(context)!.create_account,
                    color: context.colors.brightness == Brightness.dark
                        ? ColorCode.cardDark
                        : ColorCode.white,
                    borderColor: Color(ColorCode.orange),
                    borderWidth: 1.5,
                    titleColor: Color(ColorCode.orange),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: Stack(
          children: [
            GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Stack(
                children: [
                  Positioned(
                    top: 50,
                    left: 0,
                    right: 0,
                    child: SvgPicture.asset(
                      'assets/svg/background.svg',
                      fit: BoxFit.fill,
                      colorFilter: ColorFilter.mode(
                        context.theme.cardColor,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        right: 20,
                        left: 20,
                        bottom: 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              Center(
                                child: Container(
                                  margin: const EdgeInsets.only(top: 70),
                                  width: 65,
                                  height: 65,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                      image: AssetImage(
                                        'assets/image/narayan.png',
                                      ),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              // App title
                              Center(
                                child: Text(
                                  AppLocalizations.of(context)!.title,
                                  style: TextStyle(
                                    fontSize: 36,
                                    fontFamily: 'Gotu',
                                    color: Color(ColorCode.orange),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SizedBox(height: 25),
                                  Text(
                                    AppLocalizations.of(context)!.sign_in,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontFamily: 'Mukta',
                                      fontWeight: FontWeight.bold,
                                      color: context.colors.onSurface,
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    )!.sign_in_message,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Mukta',
                                      fontWeight: FontWeight.normal,
                                      color: context.colors.onSurface,
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                  MobileTextField(
                                    context: context,
                                    keyboardType: TextInputType.phone,
                                    labelText: AppLocalizations.of(
                                      context,
                                    )!.mobile_number,
                                    hintText: AppLocalizations.of(
                                      context,
                                    )!.mobile_number_hint,
                                    controller: _mobileController,
                                    onCountryChanged: (code) => setState(
                                      () => _selectedCountryCode = code,
                                    ),
                                    initialCountry: 'IN',
                                  ),
                                  SizedBox(height: 15),
                                  Consumer(
                                    builder: (context, ref, child) {
                                      final passwordVisible = ref.watch(
                                        passwordVisibilityProvider,
                                      );

                                      return CustomTextField(
                                        controller: _passwordController,
                                        hintText: AppLocalizations.of(
                                          context,
                                        )!.password,
                                        labelText: AppLocalizations.of(
                                          context,
                                        )!.password,
                                        obscureText: !passwordVisible,
                                        containerColor:
                                            context.colors.brightness ==
                                                Brightness.dark
                                            ? Color(ColorCode.rockGray)
                                            : Color(
                                                ColorCode.orange,
                                              ).withValues(alpha: 0.17),
                                        suffixIcon: Theme(
                                          data: Theme.of(context).copyWith(
                                            splashColor: Colors.transparent,
                                            highlightColor: Colors.transparent,
                                          ),
                                          child: InkWell(
                                            onTap: () =>
                                                ref
                                                        .read(
                                                          passwordVisibilityProvider
                                                              .notifier,
                                                        )
                                                        .state =
                                                    !passwordVisible,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                left: 12,
                                                right: 12,
                                                bottom: 2,
                                              ),
                                              child: SvgPicture.asset(
                                                colorFilter: ColorFilter.mode(
                                                  context.colors.onSurface,
                                                  BlendMode.srcIn,
                                                ),
                                                passwordVisible
                                                    ? 'assets/svg/eye_open.svg'
                                                    : 'assets/svg/eyes_closed.svg',
                                                width: 5,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  SizedBox(height: 10),
                                  GestureDetector(
                                    onTap: () => Navigator.pushNamed(
                                      context,
                                      AppRoutes.changePasswordScreen,
                                    ),
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.forgot_password,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontFamily: 'Mukta',
                                          fontWeight: FontWeight.w600,
                                          decoration: TextDecoration.underline,
                                          decorationColor: Color(
                                            ColorCode.orange,
                                          ),
                                          color: Color(ColorCode.orange),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
