import 'package:garage_hub/UI/screens/mechanic_screens/home_section_mechanic/home_controller_mechanic.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:get/get.dart';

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
