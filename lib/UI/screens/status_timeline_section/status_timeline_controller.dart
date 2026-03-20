import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/home_section_mechanic/home_controller_mechanic.dart';
import 'package:garage_hub/UI/screens/job_card_details_section/job_card_details_models.dart';

class StatusTimelineController extends GetxController {
  late final JobCard jobCard;
  late final List<JobCardTimelineItem> timelineItems;

  @override
  void onInit() {
    super.onInit();
    jobCard = Get.arguments as JobCard;
    timelineItems = jobCard.details.timeline;
  }
}
