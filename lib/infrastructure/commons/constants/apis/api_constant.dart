class APIConstant {

  ///com
  // static String baseUrl = "http://15.157.14.107:8000/api/v1/";
  static String baseUrl = "https://api.nehodating.com/api/v1/";
  //static String baseUrl = "http://3.96.66.138:8000/api/v1/";

  //static const String apiKey = "AIzaSyCdDPNPqjKni5pTms1uKukvS3XwQm8hhIc";
  static const String apiKey = "AIzaSyCaEd88yT9w39jf0gKaTDCMpU7TFZg-Ijo";

  ///endpoint
  static String loginAPIEP = "auth/login";
  static String googleLoginAPIEP = "auth/google-login";
  static String firebaseTokenBYLoginAPIEP = "auth/firebase";
  static String appleLoginAPIEP = "auth/apple-login";
  static String registerAPIEP = "auth/register";
  static String forgotPasswordAPIEP = "auth/forgot-password";
  static String verifyResetOTPAPIEP = "auth/verify-reset-otp";
  static String resendOTPAPIEP = "auth/resend-otp";
  static String resetPasswordAPIEP = "auth/reset-password";
  static String changePasswordAPIEP = "users/change-password";
  static String logoutAPIEP = "devices/logout";
  static String deviceLogoutAPIEP = "devices/logout-device";
  static String verifyOTPAPIEP = "auth/verify-otp";
  static String refreshTokenAPIEP = "auth/refresh";
  static String checkUserNameAPIEP = "profile/check-username";
  static String completeProfileAPIEP = "profile/complete";
  static String topMatchUserDataAPIEP = "kundli/top-matches";
  static String getProfileDataAPIEP = "profile/me/full";
  static String getNotificationSettingDataAPIEP = "user/notifications/settings";
  static String updateNotificationSettingDataAPIEP = "user/notifications/settings/update";
  static String getInterestsDataAPIEP = "interests/list";
  static String getValuesDataAPIEP = "values/list";
  static String getUserDataAPIEP = "users/me";
  static String getDevicesDataAPIEP = "devices/devices";
  static String updateProfileDataAPIEP = "profile/update";
  static String startChatConversationAPIEP = "chat/conversations/start";
  static String getChatConversationListAPIEP = "chat/conversations";
  static String getMutualMatchesAPIEP = "kundli/mutual-matches";
  static String messagesSendAPIEP = "chat/messages/send";
  static String kundliSwipeAPIEP = "kundli/swipe";
  static String blockUserAPIEP = "chat/users/block";
  static String unblockUserAPIEP = "chat/users";//{user_id}/unblock
  static String getBlockedUserAPIEP = "chat/users/blocked";
  static String deleteMessageAPIEP = "chat/messages";
  static String agoraTokenPostAPIEP = "calls/generate-token";
  static String sendNotificationAPIEP = "push-notifications/send-notification";
  static String sendCallNotificationAPIEP = "push-notifications/send-agore-notification";
  static String sendProfileForVerifyAPIEP = "face-verification/verify";
  static String reportsUserAPIEP = "reports/user";
  static String getNotificationsAPIEP = "notifications/";
  static String postContactReportAPIEP = "ticket-management/create";

  static String generalCosmicCompatibilityCompare = "kundli/general-cosmic-compatibility-compare";
  static String kundliYouLikeAPIEP = "kundli/you-like";
  static String kundliLikesYouAPIEP = "kundli/likes-you";
  static String dailyCosmicInsightsAPIEP = "kundli/daily-cosmic-insights";
  static String searchAPIEP = "users/search";
  static String matchUserId = "kundli/match/"; //matched_user_id
  static String admitRewardPointsAPIEP = "rewards/current-user/admin-rewards-points";
  static String deductRewardPointsAPIEP = "rewards/current-user/deduct-points";
  static String addBoostsAPIEP = "rewards/current-user/add-boosts";
  static String addComplimentBoostsAPIEP = "rewards/current-user/add-compliments";
  static String saveCompareMatchAPIEP = "kundli/save-compare-match";
  static String getCompareMatchListAPIEP = "kundli/compare-match-history";

}
