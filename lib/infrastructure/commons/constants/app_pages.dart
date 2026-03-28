import 'package:garage_hub/UI/screens/common_screens/change_password_setting_section/change_password_setting_screen.dart' show ChangePasswordSettingScreen;
import 'package:garage_hub/UI/screens/common_screens/forgot_password_section/forgot_password_binding.dart';
import 'package:garage_hub/UI/screens/common_screens/forgot_password_section/forgot_password_screen.dart';
import 'package:garage_hub/UI/screens/mechanic_screens/home_section_mechanic/home_mechanic_binding.dart';
import 'package:garage_hub/UI/screens/mechanic_screens/home_section_mechanic/home_screen_mechanic.dart';
import 'package:garage_hub/UI/screens/mechanic_screens/upload_image_to_job_section/upload_image_to_job_binding.dart';
import 'package:garage_hub/UI/screens/mechanic_screens/upload_image_to_job_section/upload_image_to_job_screen.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/home_inventory_manager_binding.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/home_section_inventory_manager/home_screen_inventory_manager.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/job_base_inventory_section/inventory_manager_job_base_inventory_binding.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/job_base_inventory_section/inventory_manager_job_base_inventory_screen.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/parts_section/inventory_manager_add_part_screen.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/parts_section/inventory_manager_part_details_screen.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/parts_section/inventory_manager_parts_binding.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/parts_section/inventory_manager_parts_screen.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/purchase_orders_section/inventory_manager_add_purchase_order_screen.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/purchase_orders_section/inventory_manager_purchase_order_details_screen.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/purchase_orders_section/inventory_manager_purchase_orders_binding.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/purchase_orders_section/inventory_manager_purchase_orders_screen.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/vendor_section/inventory_manager_add_vendor_screen.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/vendor_section/inventory_manager_vendor_details_screen.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/vendor_section/inventory_manager_vendors_binding.dart';
import 'package:garage_hub/UI/screens/inventory_manager_screens/vendor_section/inventory_manager_vendors_screen.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/app_pop_scope.dart';

import '../../../UI/screens/common_screens/change_password_setting_section/change_password_setting_binding.dart';
import '../../../UI/screens/common_screens/job_card_details_section/job_card_details_binding.dart';
import '../../../UI/screens/common_screens/job_card_details_section/job_card_details_screen.dart';
import '../../../UI/screens/common_screens/language_selection_section/language_selection_binding.dart';
import '../../../UI/screens/common_screens/language_selection_section/language_selection_screen.dart';
import '../../../UI/screens/common_screens/login_section/login_binding.dart';
import '../../../UI/screens/common_screens/login_section/login_screen.dart';
import '../../../UI/screens/common_screens/my_profile_section/my_profile_binding.dart';
import '../../../UI/screens/common_screens/my_profile_section/my_profile_screen.dart';
import '../../../UI/screens/common_screens/notification_section/notification_binding.dart';
import '../../../UI/screens/common_screens/notification_section/notification_screen.dart';
import '../../../UI/screens/common_screens/notification_setting_section/notification_setting_binding.dart';
import '../../../UI/screens/common_screens/notification_setting_section/notification_setting_screen.dart';
import '../../../UI/screens/common_screens/onboarding_section/onboarding_binding.dart';
import '../../../UI/screens/common_screens/onboarding_section/onboarding_screen.dart';
import '../../../UI/screens/common_screens/otp_section/otp_binding.dart';
import '../../../UI/screens/common_screens/otp_section/otp_screen.dart';
import '../../../UI/screens/common_screens/permission_section/camera_permission_screen.dart';
import '../../../UI/screens/common_screens/permission_section/notification_permission_screen.dart';
import '../../../UI/screens/common_screens/permission_section/permission_binding.dart';
import '../../../UI/screens/common_screens/permission_section/storage_permission_screen.dart';
import '../../../UI/screens/common_screens/profile_language_section/profile_language_binding.dart';
import '../../../UI/screens/common_screens/profile_language_section/profile_language_screen.dart';
import '../../../UI/screens/common_screens/profile_section/profile_binding.dart';
import '../../../UI/screens/common_screens/profile_section/profile_screen.dart';
import '../../../UI/screens/common_screens/register_section/register_binding.dart';
import '../../../UI/screens/common_screens/register_section/register_screen.dart';
import '../../../UI/screens/common_screens/reset_password_section/reset_password_binding.dart';
import '../../../UI/screens/common_screens/reset_password_section/reset_password_screen.dart';
import '../../../UI/screens/common_screens/splash_section/splash_binding.dart';
import '../../../UI/screens/common_screens/splash_section/splash_screen.dart';
import '../../../UI/screens/common_screens/status_timeline_section/status_timeline_binding.dart';
import '../../../UI/screens/common_screens/status_timeline_section/status_timeline_screen.dart';
import '../../../UI/screens/customer_screens/home_section_customer/home_customer_binding.dart';
import '../../../UI/screens/customer_screens/home_section_customer/home_screen_customer.dart';
import '../../../UI/screens/customer_screens/suggested_repairs_section/suggested_repairs_binding.dart';
import '../../../UI/screens/customer_screens/suggested_repairs_section/suggested_repairs_screen.dart';
import '../../../UI/screens/customer_screens/vehicle_service_history_section/vehicle_service_history_binding.dart';
import '../../../UI/screens/customer_screens/vehicle_service_history_section/vehicle_service_history_screen.dart';
import '../../../UI/screens/receptionist_screens/create_job_card_section/create_job_card_binding.dart';
import '../../../UI/screens/receptionist_screens/create_job_card_section/create_job_card_screen.dart';
import '../../../UI/screens/receptionist_screens/home_section_receptionist/home_receptionist_binding.dart';
import '../../../UI/screens/receptionist_screens/home_section_receptionist/home_receptionist_controller.dart'
    show HomeReceptionistController, ReceptionistHomeSection;
import '../../../UI/screens/receptionist_screens/home_section_receptionist/home_screen_receptionist.dart';
import '../../../UI/screens/receptionist_screens/create_customer_section/create_customer_binding.dart';
import '../../../UI/screens/receptionist_screens/create_customer_section/create_customer_screen.dart';
import '../../../UI/screens/receptionist_screens/customer_details_section/customer_details_binding.dart';
import '../../../UI/screens/receptionist_screens/customer_details_section/customer_details_screen.dart';
import '../../../UI/screens/receptionist_screens/dropdown_settings_section/dropdown_settings_binding.dart';
import '../../../UI/screens/receptionist_screens/dropdown_settings_section/dropdown_settings_screen.dart';
import '../../../UI/screens/receptionist_screens/inventory_section/add_part_screen.dart';
import '../../../UI/screens/receptionist_screens/inventory_section/part_details_screen.dart';
import '../../../UI/screens/receptionist_screens/inventory_section/add_vendor_screen.dart';
import '../../../UI/screens/receptionist_screens/inventory_section/vendor_details_screen.dart';
import '../../../UI/screens/receptionist_screens/inventory_section/add_purchase_order_screen.dart';
import '../../../UI/screens/receptionist_screens/inventory_section/purchase_order_details_screen.dart';
import '../../../UI/screens/receptionist_screens/billing_section/billing_estimate_details_binding.dart';
import '../../../UI/screens/receptionist_screens/billing_section/billing_estimate_details_screen.dart';
import '../../../UI/screens/receptionist_screens/billing_section/create_billing_estimate_binding.dart';
import '../../../UI/screens/receptionist_screens/billing_section/create_billing_estimate_screen.dart';
import '../../../UI/screens/receptionist_screens/job_card_details_receptionist_section/receptionist_job_card_details_binding.dart';
import '../../../UI/screens/receptionist_screens/job_card_details_receptionist_section/receptionist_job_card_details_screen.dart';
import 'app_routes.dart';


import '../../../UI/screens/common_screens/edit_profile_section/edit_profile_binding.dart';
import '../../../UI/screens/common_screens/edit_profile_section/edit_profile_screen.dart';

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
      name: RoutesConstants.homeInventoryManagerScreen,
      page: () => AppPopScope(child: const HomeInventoryManagerScreen()),
      binding: InventoryManagerHomeBinding(),
    ),
    GetPage(
      name: RoutesConstants.inventoryManagerJobBaseInventoryScreen,
      page: () => AppPopScope(child: const InventoryManagerJobBaseInventoryScreen()),
      binding: InventoryManagerJobBaseInventoryBinding(),
    ),
    GetPage(
      name: RoutesConstants.inventoryManagerPartsScreen,
      page: () => AppPopScope(child: const InventoryManagerPartsScreen()),
      binding: InventoryManagerPartsBinding(),
    ),
    GetPage(
      name: RoutesConstants.inventoryManagerAddPartScreen,
      page: () => AppPopScope(child: const InventoryManagerAddPartScreen()),
    ),
    GetPage(
      name: RoutesConstants.inventoryManagerPartDetailsScreen,
      page: () => AppPopScope(child: const InventoryManagerPartDetailsScreen()),
    ),
    GetPage(
      name: RoutesConstants.inventoryManagerVendorsScreen,
      page: () => AppPopScope(child: const InventoryManagerVendorsScreen()),
      binding: InventoryManagerVendorsBinding(),
    ),
    GetPage(
      name: RoutesConstants.inventoryManagerAddVendorScreen,
      page: () => AppPopScope(child: const InventoryManagerAddVendorScreen()),
    ),
    GetPage(
      name: RoutesConstants.inventoryManagerVendorDetailsScreen,
      page: () => AppPopScope(child: const InventoryManagerVendorDetailsScreen()),
    ),
    GetPage(
      name: RoutesConstants.inventoryManagerPurchaseOrdersScreen,
      page: () => AppPopScope(child: const InventoryManagerPurchaseOrdersScreen()),
      binding: InventoryManagerPurchaseOrdersBinding(),
    ),
    GetPage(
      name: RoutesConstants.inventoryManagerAddPurchaseOrderScreen,
      page: () => AppPopScope(child: const InventoryManagerAddPurchaseOrderScreen()),
    ),
    GetPage(
      name: RoutesConstants.inventoryManagerPurchaseOrderDetailsScreen,
      page: () =>
          AppPopScope(child: const InventoryManagerPurchaseOrderDetailsScreen()),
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
    GetPage(
      name: RoutesConstants.createCustomerScreen,
      page: () => AppPopScope(child: const CreateCustomerScreen()),
      binding: CreateCustomerBinding(),
    ),
    GetPage(
      name: RoutesConstants.customerDetailsScreen,
      page: () => AppPopScope(child: const CustomerDetailsScreen()),
      binding: CustomerDetailsBinding(),
    ),
    GetPage(
      name: RoutesConstants.addPartScreen,
      page: () => AppPopScope(child: const AddPartScreen()),
    ),
    GetPage(
      name: RoutesConstants.partDetailsScreen,
      page: () => AppPopScope(child: const PartDetailsScreen()),
    ),
    GetPage(
      name: RoutesConstants.addVendorScreen,
      page: () => AppPopScope(child: const AddVendorScreen()),
    ),
    GetPage(
      name: RoutesConstants.vendorDetailsScreen,
      page: () => AppPopScope(child: const VendorDetailsScreen()),
    ),
    GetPage(
      name: RoutesConstants.addPurchaseOrderScreen,
      page: () => AppPopScope(child: const AddPurchaseOrderScreen()),
    ),
    GetPage(
      name: RoutesConstants.dropdownSettingsScreen,
      page: () => AppPopScope(child: const DropdownSettingsScreen()),
      binding: DropdownSettingsBinding(),
    ),
    GetPage(
      name: RoutesConstants.purchaseOrderDetailsScreen,
      page: () => AppPopScope(child: const PurchaseOrderDetailsScreen()),
    ),
    GetPage(
      name: RoutesConstants.createBillingEstimateScreen,
      page: () => AppPopScope(child: const CreateBillingEstimateScreen()),
      binding: CreateBillingEstimateBinding(),
    ),
    GetPage(
      name: RoutesConstants.billingEstimateDetailsScreen,
      page: () => AppPopScope(child: const BillingEstimateDetailsScreen()),
      binding: BillingEstimateDetailsBinding(),
    ),
  ];
}
