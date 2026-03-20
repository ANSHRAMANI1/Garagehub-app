import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_pop_scope.dart';

import '../../../UI/screens/receptionist_section/job_card_details_receptionist_section/receptionist_job_card_details_binding.dart';
import '../../../UI/screens/receptionist_section/job_card_details_receptionist_section/receptionist_job_card_details_screen.dart';
import '../../../UI/screens/splash_section/splash_binding.dart';
import '../../../UI/screens/splash_section/splash_screen.dart';
import 'app_routes.dart';

import 'package:garage_hub/UI/screens/onboarding_section/onboarding_screen.dart';
import 'package:garage_hub/UI/screens/onboarding_section/onboarding_binding.dart';
import 'package:garage_hub/UI/screens/language_selection_section/language_selection_screen.dart';
import 'package:garage_hub/UI/screens/language_selection_section/language_selection_binding.dart';
import '../../../UI/screens/register_section/register_screen.dart';
import '../../../UI/screens/register_section/register_binding.dart';
import '../../../UI/screens/login_section/login_screen.dart';
import '../../../UI/screens/login_section/login_binding.dart';
import '../../../UI/screens/forgot_password_section/forgot_password_screen.dart';
import '../../../UI/screens/forgot_password_section/forgot_password_binding.dart';
import '../../../UI/screens/otp_section/otp_screen.dart';
import '../../../UI/screens/otp_section/otp_binding.dart';
import '../../../UI/screens/reset_password_section/reset_password_screen.dart';
import '../../../UI/screens/reset_password_section/reset_password_binding.dart';
import '../../../UI/screens/permission_section/camera_permission_screen.dart';
import '../../../UI/screens/permission_section/notification_permission_screen.dart';
import '../../../UI/screens/permission_section/storage_permission_screen.dart';
import '../../../UI/screens/permission_section/permission_binding.dart';
import '../../../UI/screens/notification_section/notification_screen.dart';
import '../../../UI/screens/notification_section/notification_binding.dart';
import '../../../UI/screens/notification_setting_section/notification_setting_binding.dart';
import '../../../UI/screens/notification_setting_section/notification_setting_screen.dart';
import '../../../UI/screens/my_profile_section/my_profile_binding.dart';
import '../../../UI/screens/my_profile_section/my_profile_screen.dart';
import '../../../UI/screens/edit_profile_section/edit_profile_binding.dart';
import '../../../UI/screens/edit_profile_section/edit_profile_screen.dart';
import '../../../UI/screens/profile_language_section/profile_language_binding.dart';
import '../../../UI/screens/profile_language_section/profile_language_screen.dart';
import '../../../UI/screens/profile_section/profile_screen.dart';
import '../../../UI/screens/profile_section/profile_binding.dart';
import '../../../UI/screens/home_section_mechanic/home_screen_mechanic.dart';
import '../../../UI/screens/home_section_mechanic/home_mechanic_binding.dart';
import '../../../UI/screens/home_section_customer/home_screen_customer.dart';
import '../../../UI/screens/home_section_customer/home_customer_binding.dart';
import '../../../UI/screens/home_section_receptionist/home_screen_receptionist.dart';
import '../../../UI/screens/home_section_receptionist/home_receptionist_binding.dart';
import '../../../UI/screens/home_section_receptionist/home_receptionist_controller.dart';
import '../../../UI/screens/vehicle_service_history_section/vehicle_service_history_screen.dart';
import '../../../UI/screens/vehicle_service_history_section/vehicle_service_history_binding.dart';
import '../../../UI/screens/suggested_repairs_section/suggested_repairs_screen.dart';
import '../../../UI/screens/suggested_repairs_section/suggested_repairs_binding.dart';
import '../../../UI/screens/job_card_details_section/job_card_details_binding.dart';
import '../../../UI/screens/job_card_details_section/job_card_details_screen.dart';
import '../../../UI/screens/status_timeline_section/status_timeline_binding.dart';
import '../../../UI/screens/status_timeline_section/status_timeline_screen.dart';
import '../../../UI/screens/upload_image_to_job_section/upload_image_to_job_binding.dart';
import '../../../UI/screens/upload_image_to_job_section/upload_image_to_job_screen.dart';
import '../../../UI/screens/change_password_setting_section/change_password_setting_binding.dart';
import '../../../UI/screens/change_password_setting_section/change_password_setting_screen.dart';
import '../../../UI/screens/create_job_card_section/create_job_card_binding.dart';
import '../../../UI/screens/create_job_card_section/create_job_card_screen.dart';

class AppPages {
  static String initial = RoutesConstants.splashScreen;
  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: RoutesConstants.splashScreen,
      page: () => AppPopScope(child: const SplashScreen()),
      binding: SplashBinding(),
    ),
    GetPage(
      name: RoutesConstants.onBoardScreen,
      page: () => AppPopScope(child: const OnboardingScreen()),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: RoutesConstants.languageSelectionScreen,
      page: () => AppPopScope(child: const LanguageSelectionScreen()),
      binding: LanguageSelectionBinding(),
    ),
    GetPage(
      name: RoutesConstants.registerScreen,
      page: () => AppPopScope(child: const RegisterScreen()),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: RoutesConstants.loginScreen,
      page: () => AppPopScope(child: const LoginScreen()),
      binding: LoginBinding(),
    ),
    GetPage(
      name: RoutesConstants.forgotPasswordScreen,
      page: () => AppPopScope(child: const ForgotPasswordScreen()),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: RoutesConstants.otpScreen,
      page: () => AppPopScope(child: const OtpScreen()),
      binding: OtpBinding(),
    ),
    GetPage(
      name: RoutesConstants.resetPasswordScreen,
      page: () => AppPopScope(child: const ResetPasswordScreen()),
      binding: ResetPasswordBinding(),
    ),
    GetPage(
      name: RoutesConstants.cameraPermissionScreen,
      page: () => AppPopScope(child: CameraPermissionScreen()),
      binding: PermissionBinding(),
    ),
    GetPage(
      name: RoutesConstants.notificationPermissionScreen,
      page: () => AppPopScope(child: NotificationPermissionScreen()),
      binding: PermissionBinding(),
    ),
    GetPage(
      name: RoutesConstants.storagePermissionScreen,
      page: () => AppPopScope(child: const StoragePermissionScreen()),
      binding: PermissionBinding(),
    ),
    GetPage(
      name: RoutesConstants.notificationsScreen,
      page: () => AppPopScope(child: const NotificationScreen()),
      binding: NotificationBinding(),
    ),
    GetPage(
      name: RoutesConstants.notificationSettingScreen,
      page: () => AppPopScope(child: const NotificationSettingScreen()),
      binding: NotificationSettingBinding(),
    ),
    GetPage(
      name: RoutesConstants.profileScreen,
      page: () => AppPopScope(child: const ProfileSettingScreen()),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: RoutesConstants.myProfileScreen,
      page: () => AppPopScope(child: const MyProfileScreen()),
      binding: MyProfileBinding(),
    ),
    GetPage(
      name: RoutesConstants.editProfileScreen,
      page: () => AppPopScope(child: const EditProfileScreen()),
      binding: EditProfileBinding(),
    ),
    GetPage(
      name: RoutesConstants.profileLanguageScreen,
      page: () => AppPopScope(child: const ProfileLanguageScreen()),
      binding: ProfileLanguageBinding(),
    ),
    GetPage(
      name: RoutesConstants.changePasswordSettingProfileScreen,
      page: () => AppPopScope(child: const ChangePasswordSettingScreen()),
      binding: ChangePasswordSettingBinding(),
    ),
    GetPage(
      name: RoutesConstants.homeScreen,
      page: () => AppPopScope(child: const HomeScreen()),
      binding: HomeBinding(),
    ),
    GetPage(
      name: RoutesConstants.homeCustomerScreen,
      page: () => AppPopScope(child: const HomeCustomerScreen()),
      binding: HomeCustomerBinding(),
    ),
    GetPage(
      name: RoutesConstants.homeReceptionistScreen,
      page: () => AppPopScope(
        onRootBack: () {
          final HomeReceptionistController controller =
              Get.find<HomeReceptionistController>();
          if (controller.currentSection != ReceptionistHomeSection.home) {
            controller.onHomeTap();
            return true;
          }
          return false;
        },
        child: const HomeReceptionistScreen(),
      ),
      binding: HomeReceptionistBinding(),
    ),
    GetPage(
      name: RoutesConstants.vehicleServiceHistoryScreen,
      page: () => AppPopScope(child: const VehicleServiceHistoryScreen()),
      binding: VehicleServiceHistoryBinding(),
    ),
    GetPage(
      name: RoutesConstants.suggestedRepairsScreen,
      page: () => AppPopScope(child: const SuggestedRepairsScreen()),
      binding: SuggestedRepairsBinding(),
    ),
    GetPage(
      name: RoutesConstants.jobCardDetailsScreen,
      page: () => AppPopScope(child: const JobCardDetailsScreen()),
      binding: JobCardDetailsBinding(),
    ),
    GetPage(
      name: RoutesConstants.statusTimelineScreen,
      page: () => AppPopScope(child: const StatusTimelineScreen()),
      binding: StatusTimelineBinding(),
    ),
    GetPage(
      name: RoutesConstants.uploadImageToJobScreen,
      page: () => AppPopScope(child: const UploadImageToJobScreen()),
      binding: UploadImageToJobBinding(),
    ),
    GetPage(
      name: RoutesConstants.createJobCardScreen,
      page: () => AppPopScope(child: const CreateJobCardScreen()),
      binding: CreateJobCardBinding(),
    ),
    GetPage(
      name: RoutesConstants.receptionistJobCardDetailsScreen,
      page: () => AppPopScope(child: const ReceptionistJobCardDetailsScreen()),
      binding: ReceptionistJobCardDetailsBinding(),
    ),
  ];
}
