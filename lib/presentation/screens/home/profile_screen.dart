import 'dart:io';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:varadvani/core/extensions/extension.dart';
import 'package:varadvani/core/resources/params/profile/update_profile_params.dart';
import 'package:varadvani/core/routes/app_routes.dart';
import 'package:varadvani/core/service/sign_out_service.dart';
import 'package:varadvani/core/service/storage_service.dart';
import 'package:varadvani/domain/entities/auth/user_entity.dart';
import 'package:varadvani/l10n/app_localizations.dart';
import 'package:varadvani/presentation/providers/auth/sign_out_provider.dart';
import 'package:varadvani/presentation/providers/network/internet_provider.dart';
import 'package:varadvani/presentation/providers/profile/delete_profile_provider.dart';
import 'package:varadvani/presentation/providers/profile/get_profile_provider.dart';
import 'package:varadvani/presentation/providers/profile/update_profile_image_provider.dart';
import 'package:varadvani/presentation/providers/profile/update_profile_provider.dart';
import 'package:varadvani/presentation/widgets/comman_bottom_sheet.dart';
import 'package:varadvani/presentation/widgets/custom_button.dart';
import 'package:varadvani/presentation/widgets/loader_dialog.dart';
import 'package:varadvani/presentation/widgets/retry_view.dart';
import 'package:varadvani/presentation/widgets/snackbar_helper.dart';
import 'package:varadvani/presentation/widgets/text_fields/custom_text_field.dart';
import 'package:varadvani/presentation/widgets/widget_helper.dart';
import 'package:varadvani/theme/color_code.dart';

final textFieldVisibilityProvider = StateProvider<bool>((ref) => false);
final uploadedProfileImageProvider = StateProvider<File?>((ref) => null);

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final TextEditingController _personalIdController = TextEditingController();
  final TextEditingController _familyIdController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();

  bool _controllersInitialized = false;
  bool isLoading = true;
  UserEntity? _latestUser;
  String? _profileImageUrl;
  File? _pendingImage;

  @override
  void initState() {
    super.initState();
    final currentState = ref.read(getProfileProvider);
    if (currentState.data != null) {
      _latestUser = currentState.data!.data.user;
      _profileImageUrl = _latestUser!.profileUrl;
      _initControllers(_latestUser!);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(getProfileProvider.notifier).getProfile();
      });
    }
  }

  @override
  void dispose() {
    _personalIdController.dispose();
    _familyIdController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  void _initControllers(UserEntity user) {
    if (_controllersInitialized) return;
    _personalIdController.text = user.personalCustomId;
    _familyIdController.text = user.familyCustomId;
    _phoneController.text = user.phoneNumber;
    _emailController.text = user.email;
    _addressController.text = user.address;
    _cityController.text = user.city;
    _stateController.text = user.state;
    _countryController.text = user.country;
    _pincodeController.text = user.pincode;
    _controllersInitialized = true;
  }

  void _resetControllers(UserEntity user) {
    _familyIdController.text = user.familyCustomId;
    _phoneController.text = user.phoneNumber;
    _emailController.text = user.email;
    _addressController.text = user.address;
    _cityController.text = user.city;
    _stateController.text = user.state;
    _countryController.text = user.country;
    _pincodeController.text = user.pincode;
  }

  void _onSave() {
    final storageService = ref.read(storageServiceProvider);

    ref
        .read(updateProfileProvider.notifier)
        .updateProfile(
          UpdateProfileParams(
            id: storageService.getUserId() ?? '',
            familyId: _familyIdController.text.trim(),
            phoneNumber: _phoneController.text.trim(),
            email: _emailController.text.trim(),
            address: _addressController.text.trim(),
            city: _cityController.text.trim(),
            state: _stateController.text.trim(),
            country: _countryController.text.trim(),
            pincode: _pincodeController.text.trim(),
          ),
        );
  }

  Future<File> compressImage(File file) async {
    final tempDir = await getTemporaryDirectory();
    final targetPath =
        '${tempDir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final compressedBytes = await FlutterImageCompress.compressWithFile(
      file.absolute.path,
      minWidth: 512,
      minHeight: 512,
      quality: 60,
      format: CompressFormat.jpeg,
    );

    final compressedFile = File(targetPath);
    await compressedFile.writeAsBytes(compressedBytes!);

    return compressedFile;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return;

    File imageFile = File(pickedFile.path);
    int fileSize = await imageFile.length();
    double fileSizeMB = fileSize / (1024 * 1024);

    if (!mounted) return;

    if (fileSizeMB > 2) {
      SnackbarHelper.show(
        context: context,
        message: 'Image size should be less than 2MB',
      );
      return;
    }

    File finalFile = await compressImage(imageFile);
    if (!mounted) return;
    _pendingImage = finalFile;

    MultipartFile file = await MultipartFile.fromFile(finalFile.path);
    ref
        .read(updateProfileImageProvider.notifier)
        .updateProfileImage(FormData.fromMap({'profileImage': file}));
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(getProfileProvider);
    final isEditing = ref.watch(textFieldVisibilityProvider);
    final isDark = context.colors.brightness == Brightness.dark;

    ref.listen<ProfileState>(getProfileProvider, (previous, next) {
      if (next.data != null) {
        _latestUser = next.data!.data.user;
        _initControllers(_latestUser!);
        _profileImageUrl = _latestUser!.profileUrl;
      }
      if (next.error != null) {
        final error = next.error!;

        if (!error.contains('TOKEN_EXPIRED') &&
            !error.contains('Access token expired')) {
          SnackbarHelper.show(context: context, message: error);
        }
      }
    });

    ref.listen<UpdateProfileState>(updateProfileProvider, (previous, next) {
      if (next.isLoading) {
        LoaderDialog.show(
          context,
          message: AppLocalizations.of(context)!.updating_profile,
        );
      }
      if (next.data != null && previous?.isLoading == true) {
        LoaderDialog.hide(context);
        SnackbarHelper.show(
          context: context,
          message: context.l10n.profile_updated,
        );

        _latestUser = next.data!.data.user;
        _controllersInitialized = false;
        _initControllers(_latestUser!);

        ref.read(getProfileProvider.notifier).setProfile(next.data!);

        ref.read(textFieldVisibilityProvider.notifier).state = false;
      }
      if (next.error != null) {
        if (previous?.isLoading == true) {
          LoaderDialog.hide(context);
        }
        SnackbarHelper.show(context: context, message: next.error!);
      }
    });

    ref.listen<SignOutState>(signOutProvider, (previous, next) async {
      if (next.isLoading) {
        LoaderDialog.show(
          context,
          message: AppLocalizations.of(context)!.logging_out,
        );
      }
      if (next.error != null) {
        final message = next.validationErrors.isNotEmpty
            ? next.validationErrors.join('\n')
            : next.error!;
        SnackbarHelper.show(context: context, message: message);
      }
      if (next.data != null) {
        SnackbarHelper.show(context: context, message: context.l10n.logged_out);
        await ref.read(signOutServiceProvider).signOut(context);
      }
    });

    ref.listen<DeleteProfileState>(deleteProfileProvider, (previous, next) {
      if (next.isLoading) {
        LoaderDialog.show(
          context,
          message: AppLocalizations.of(context)!.deleting_account,
        );
      }
      if (next.error != null) {
        final message = next.validationErrors.isNotEmpty
            ? next.validationErrors.join('\n')
            : next.error!;
        SnackbarHelper.show(context: context, message: message);
      }
      if (next.data != null) {
        SnackbarHelper.show(context: context, message: next.data!.message);
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.signUpScreen,
          (_) => false,
        );
      }
    });

    ref.listen<UpdateProfileImageState>(updateProfileImageProvider, (
      previous,
      next,
    ) {
      if (next.isLoading) {
        LoaderDialog.show(
          context,
          message: AppLocalizations.of(context)!.updating_image,
        );
      }
      if (next.error != null) {
        if (previous?.isLoading == true) {
          LoaderDialog.hide(context);
        }
        _pendingImage = null;
        final message = next.validationErrors.isNotEmpty
            ? next.validationErrors.join('\n')
            : next.error!;
        SnackbarHelper.show(context: context, message: message);
      }
      if (next.data != null && previous?.isLoading == true) {
        LoaderDialog.hide(context);
        SnackbarHelper.show(
          context: context,
          message: context.l10n.profile_image_uploaded,
        );

        if (_pendingImage != null) {
          ref.read(uploadedProfileImageProvider.notifier).state = _pendingImage;
          _pendingImage = null;
        }
      }
    });

    ref.listen<AsyncValue<bool>>(internetProvider, (previous, next) {
      final wasOffline = previous?.value == false;
      final isOnline = next.value == true;
      final failed = ref.read(getProfileProvider).error != null;

      if (wasOffline && isOnline && failed) {
        ref.read(getProfileProvider.notifier).getProfile();
      }
    });

    final showLoader =
        profileState.isLoading ||
        (profileState.data == null && profileState.error == null);
    final showRetry = !showLoader && profileState.data == null;

    return showLoader
        ? Center(child: WidgetHelper.buildLoader())
        : showRetry
        ? RetryView(
            message: profileState.error ?? context.l10n.something_went_wrong,
            onRetry: () => ref.read(getProfileProvider.notifier).getProfile(),
          )
        : Stack(
            children: [
              GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      right: 20,
                      left: 20,
                      top: 10,
                      bottom: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          spacing: 20,
                          children: [
                            Stack(
                              children: [
                                _buildAvatar(isDark),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: GestureDetector(
                                    onTap: _pickImage,
                                    child: CircleAvatar(
                                      radius: 15,
                                      backgroundColor: Color(ColorCode.orange),
                                      child: SvgPicture.asset(
                                        'assets/svg/camera.svg',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Expanded(
                              child: Text(
                                profileState.data == null
                                    ? ''
                                    : profileState.data!.data.user.name,
                                style: TextStyle(
                                  fontSize: 26,
                                  fontFamily: 'Mukta_medium',
                                  color: context.colors.onSurface,
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 35),
                        CustomTextField(
                          controller: _personalIdController,
                          hintText: '',
                          isFixed: true,
                          readOnly: true,
                          labelText: AppLocalizations.of(context)!.personal_id,
                          containerColor:
                              context.colors.brightness == Brightness.dark
                              ? Color(ColorCode.rockGray)
                              : Color(ColorCode.lightGray),
                          borderColor: context.colors.onSurface,
                          borderWidth: 1,
                          labelColor: context.colors.onSurface,
                        ),
                        SizedBox(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.profile_details,
                              style: TextStyle(
                                fontSize: 18,
                                fontFamily: 'Mukta_semibold',
                                fontWeight: FontWeight.normal,
                                color: context.colors.onSurface,
                                letterSpacing: 0,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                final notifier = ref.read(
                                  textFieldVisibilityProvider.notifier,
                                );
                                if (isEditing && _latestUser != null) {
                                  _resetControllers(_latestUser!);
                                }
                                notifier.state = !isEditing;
                              },
                              child: isEditing
                                  ? Text(
                                      AppLocalizations.of(context)!.cancel,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontFamily: 'Mukta',
                                        color: Color(ColorCode.orange),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    )
                                  : SvgPicture.asset('assets/svg/edit.svg'),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                        Column(
                          spacing: 15,
                          children: [
                            CustomTextField(
                              controller: _familyIdController,
                              hintText: '',
                              readOnly: !isEditing,
                              labelText: AppLocalizations.of(
                                context,
                              )!.family_id,
                              containerColor: Color(
                                isDark ? ColorCode.cardDark : ColorCode.white,
                              ),
                              borderColor: context.colors.onSurface,
                              borderWidth: 1,
                              labelColor: context.colors.onSurface,
                            ),
                            CustomTextField(
                              controller: _phoneController,
                              hintText: '',
                              readOnly: !isEditing,
                              labelText: AppLocalizations.of(
                                context,
                              )!.mobile_number,
                              containerColor: Color(
                                isDark ? ColorCode.cardDark : ColorCode.white,
                              ),
                              borderColor: context.colors.onSurface,
                              borderWidth: 1,
                              labelColor: context.colors.onSurface,
                            ),
                            CustomTextField(
                              controller: _emailController,
                              hintText: '',
                              readOnly: !isEditing,
                              labelText: AppLocalizations.of(context)!.email,
                              containerColor: Color(
                                isDark ? ColorCode.cardDark : ColorCode.white,
                              ),
                              borderColor: context.colors.onSurface,
                              borderWidth: 1,
                              labelColor: context.colors.onSurface,
                            ),
                            CustomTextField(
                              controller: _addressController,
                              hintText: '',
                              readOnly: !isEditing,
                              labelText: AppLocalizations.of(context)!.address,
                              containerColor: Color(
                                isDark ? ColorCode.cardDark : ColorCode.white,
                              ),
                              borderColor: context.colors.onSurface,
                              borderWidth: 1,
                              labelColor: context.colors.onSurface,
                            ),
                            CustomTextField(
                              controller: _cityController,
                              hintText: '',
                              readOnly: !isEditing,
                              labelText: AppLocalizations.of(context)!.city,
                              containerColor: Color(
                                isDark ? ColorCode.cardDark : ColorCode.white,
                              ),
                              borderColor: context.colors.onSurface,
                              borderWidth: 1,
                              labelColor: context.colors.onSurface,
                            ),
                            CustomTextField(
                              controller: _stateController,
                              hintText: '',
                              readOnly: !isEditing,
                              labelText: AppLocalizations.of(context)!.state,
                              containerColor: Color(
                                isDark ? ColorCode.cardDark : ColorCode.white,
                              ),
                              borderColor: context.colors.onSurface,
                              borderWidth: 1,
                              labelColor: context.colors.onSurface,
                            ),
                            CustomTextField(
                              controller: _countryController,
                              hintText: '',
                              readOnly: !isEditing,
                              labelText: AppLocalizations.of(context)!.country,
                              containerColor: Color(
                                isDark ? ColorCode.cardDark : ColorCode.white,
                              ),
                              borderColor: context.colors.onSurface,
                              borderWidth: 1,
                              labelColor: context.colors.onSurface,
                            ),
                            CustomTextField(
                              controller: _pincodeController,
                              hintText: '',
                              readOnly: !isEditing,
                              labelText: AppLocalizations.of(context)!.pincode,
                              containerColor: Color(
                                isDark ? ColorCode.cardDark : ColorCode.white,
                              ),
                              borderColor: context.colors.onSurface,
                              borderWidth: 1,
                              labelColor: context.colors.onSurface,
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                        if (isEditing)
                          CustomButton(
                            onPressed: _onSave,
                            title: AppLocalizations.of(context)!.update,
                          ),
                        SizedBox(height: 40),
                        Container(
                          height: 110,
                          padding: EdgeInsets.only(
                            left: 15,
                            top: 7,
                            bottom: 7,
                            right: 15,
                          ),
                          decoration: BoxDecoration(
                            color: Color(
                              isDark ? ColorCode.cardDark : ColorCode.white,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                            border: Border.all(
                              color: context.colors.onSurface.withValues(
                                alpha: 0.2,
                              ),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            spacing: 10,
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              InkWell(
                                onTap: () => CommonBottomSheet.show(
                                  context,
                                  message: AppLocalizations.of(
                                    context,
                                  )!.logout_message,
                                  positiveButtonText: AppLocalizations.of(
                                    context,
                                  )!.logout,
                                  negativeButtonText: AppLocalizations.of(
                                    context,
                                  )!.cancel,
                                  onPositivePressed: () => ref
                                      .read(signOutProvider.notifier)
                                      .signOut(),
                                  onNegativePressed: () =>
                                      Navigator.pop(context),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      spacing: 10,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        SvgPicture.asset(
                                          'assets/svg/logout.svg',
                                        ),
                                        Text(
                                          AppLocalizations.of(context)!.logout,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontFamily: 'Mukta_medium',
                                            fontWeight: FontWeight.w500,
                                            color: Color(ColorCode.orange),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Transform.rotate(
                                      angle: math.pi * 1.5,
                                      child: SvgPicture.asset(
                                        'assets/svg/down_arrow.svg',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Divider(
                                height: 1,
                                color: Color(
                                  context.colors.brightness == Brightness.dark
                                      ? ColorCode.white
                                      : ColorCode.darkGray,
                                ).withValues(alpha: 0.2),
                              ),
                              InkWell(
                                splashColor: Colors.transparent,
                                onTap: () => CommonBottomSheet.show(
                                  context,
                                  message: AppLocalizations.of(
                                    context,
                                  )!.delete_account_message,
                                  positiveButtonText: AppLocalizations.of(
                                    context,
                                  )!.delete,
                                  negativeButtonText: AppLocalizations.of(
                                    context,
                                  )!.no,
                                  onPositivePressed: () => ref
                                      .read(deleteProfileProvider.notifier)
                                      .deleteProfile(),
                                  onNegativePressed: () =>
                                      Navigator.pop(context),
                                  positiveButtonColor: ColorCode.red,
                                  negativeButtonColor: Color(ColorCode.red),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      spacing: 10,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        SvgPicture.asset(
                                          'assets/svg/delete.svg',
                                        ),
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.delete_account,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontFamily: 'Mukta_medium',
                                            fontWeight: FontWeight.w500,
                                            color: Color(ColorCode.red),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Transform.rotate(
                                      angle: math.pi * 1.5,
                                      child: SvgPicture.asset(
                                        'assets/svg/down_arrow.svg',
                                      ),
                                    ),
                                  ],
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
            ],
          );
  }

  Widget _buildAvatar(bool isDark) {
    final uploaded = ref.watch(uploadedProfileImageProvider);
    final hasUrl = _profileImageUrl != null && _profileImageUrl!.isNotEmpty;
    final hasImage = uploaded != null || hasUrl;

    return CircleAvatar(
      radius: 40,
      backgroundColor: isDark
          ? Color(ColorCode.cardDark)
          : Color(ColorCode.gray),
      backgroundImage: uploaded != null
          ? FileImage(uploaded)
          : (hasUrl ? NetworkImage(_profileImageUrl!) : null),
      child: hasImage
          ? null
          : SvgPicture.asset(
              width: 35,
              'assets/svg/profile_fill.svg',
              colorFilter: ColorFilter.mode(
                isDark
                    ? Color(ColorCode.lightGray)
                    : Color(ColorCode.darkGray).withValues(alpha: 0.6),
                BlendMode.srcIn,
              ),
            ),
    );
  }
}
