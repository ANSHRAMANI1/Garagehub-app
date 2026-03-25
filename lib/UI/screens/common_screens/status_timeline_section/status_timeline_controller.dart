import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';
import 'package:get/get.dart';

class StatusTimelineController extends GetxController {
  late final JobCard jobCard;
  late final List<JobCardTimelineItem> timelineItems;

  @override
  void onInit() {
    super.onInit();
    jobCard = Get.arguments as JobCard;
    timelineItems = _buildTimelineItems();
  }

  List<JobCardTimelineItem> _buildTimelineItems() {
    if (jobCard.status != JobCardStatus.estimationDeclined) {
      return jobCard.details.timeline;
    }

    final List<JobCardTimelineItem> baseItems = jobCard.details.timeline;
    if (baseItems.length < 3) {
      return baseItems;
    }

    return <JobCardTimelineItem>[
      baseItems[0],
      baseItems[1],
      JobCardTimelineItem(
        title: 'Estimation Declined',
        description: 'Customer declined the estimate and the request was closed.',
        timestamp: baseItems[2].timestamp,
        isCompleted: true,
      ),
    ];
  }
}
