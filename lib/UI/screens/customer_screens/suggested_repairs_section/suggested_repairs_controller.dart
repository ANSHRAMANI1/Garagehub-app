import 'package:get/get.dart';
import 'package:garage_hub/infrastructure/models/job_card.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/models/customer_home_models.dart';
import 'package:garage_hub/infrastructure/models/job_card_details_model.dart';
import 'package:garage_hub/infrastructure/models/job_card_status.dart';

class SuggestedRepairsController extends GetxController {
  final List<SuggestedRepairCard> repairs = <SuggestedRepairCard>[];
  final List<String> _timelineTitles = <String>[
    'Job Card Created',
    'Diagnosis Started',
    'Estimate Approved',
    'Work In Progress',
    'Completed',
    'Ready for Pickup',
  ];

  @override
  void onInit() {
    super.onInit();
    _loadDemoData();
  }

  void _loadDemoData() {
    repairs
      ..clear()
      ..addAll(
        <SuggestedRepairCard>[
          SuggestedRepairCard(
            jobId: 'JC-10231',
            status: AppConstants.waitingForApprovalText.tr,
            title: AppConstants.tireRotationBalancingTitle.tr,
            description: AppConstants.tireRotationBalancingDesc.tr,
            isApprovalRequired: false,
          ),
          SuggestedRepairCard(
            jobId: 'JC-10231',
            status: AppConstants.approvedStatusText.tr,
            title: AppConstants.tireRotationBalancingTitle.tr,
            description: AppConstants.tireRotationBalancingDesc.tr,
            isApprovalRequired: false,
          ),
          SuggestedRepairCard(
            jobId: 'JC-10231',
            status: AppConstants.declinedStatusText.tr,
            title: AppConstants.tireRotationBalancingTitle.tr,
            description: AppConstants.tireRotationBalancingDesc.tr,
            isApprovalRequired: false,
          ),
          SuggestedRepairCard(
            jobId: 'JC-10231',
            status: AppConstants.declinedStatusText.tr,
            title: AppConstants.tireRotationBalancingTitle.tr,
            description: AppConstants.tireRotationBalancingDesc.tr,
            isApprovalRequired: false,
          ),
        ],
      );
  }

  JobCard buildJobCardFromRepair(SuggestedRepairCard repair) {
    final bool isPending =
        repair.status.toLowerCase() == AppConstants.waitingForApprovalText.tr.toLowerCase();
    return JobCard(
      recordId: '',
      jobId: repair.jobId,
      status: isPending
          ? JobCardStatus.sentForApproval
          : JobCardStatusX.fromValue(repair.status),
      customerName: 'Customer',
      vehicleNumber: 'GJ 01 AB 1234',
      price: '₹ 700.00',
      date: '11 Apr 2024',
      imageUrl: '',
      details: _buildJobCardDetails(),
    );
  }

  JobCardDetailsData _buildJobCardDetails() {
    return JobCardDetailsData(
      headingStatus: 'On working',
      elapsedTime: '01 : 20 : 11',
      progressLabel: '1h',
      progressValue: 0.2,
      customerInfo: const <DetailInfoRow>[
        DetailInfoRow(label: 'Garage name', value: 'Shree Auto garage'),
        DetailInfoRow(label: 'Contact Number', value: '9999977891'),
        DetailInfoRow(label: 'Address', value: '123, katargam, surat'),
      ],
      vehicleInfo: const <DetailInfoRow>[
        DetailInfoRow(label: 'Brand name', value: 'Maruti Suzuki'),
        DetailInfoRow(label: 'Vehicle type', value: 'Sedan'),
        DetailInfoRow(label: 'Vehicle no.', value: 'GJ 01 AB 1234'),
        DetailInfoRow(label: 'Fuel type', value: 'Petrol'),
        DetailInfoRow(label: 'Vehicle make', value: 'Swift VXI'),
        DetailInfoRow(label: 'Year of Manufacture', value: '2018'),
      ],
      workDetails: const WorkRequestedDetails(
        serviceType: 'Comprehensive',
        serviceName: 'Brake System Inspection and Repair',
        complaint:
            'Replace Front Brake Pads and Rotors (Severe wear detected). Inspect and Bleed Brake Fluid',
        imageCount: 2,
      ),
      notes: const <JobCardNote>[],
      timeline: _buildTimelineItems(2),
      partsInfo: const <DetailInfoRow>[
        DetailInfoRow(label: 'Part code', value: 'PC-001'),
        DetailInfoRow(label: 'Part name', value: 'Engine Oil 5W30'),
        DetailInfoRow(label: 'Quantity Required', value: '2'),
        DetailInfoRow(label: 'Price', value: '₹ 120.00'),
      ],
      estimatedCost: const <CostInfoRow>[
        CostInfoRow(label: 'Labor cost', value: '₹ 285.00'),
        CostInfoRow(label: 'Parts Cost', value: '₹ 200.00'),
        CostInfoRow(label: 'GST', value: '18 %'),
        CostInfoRow(label: 'Total', value: '₹ 700.00', isHighlighted: true),
      ],
    );
  }

  List<JobCardTimelineItem> _buildTimelineItems(int currentStageIndex) {
    final List<JobCardTimelineItem> baseItems = _timelineTitles
        .map(
          (title) => JobCardTimelineItem(
            title: title,
            description: 'Vehicle update available.',
            timestamp: '2025-12-09 / 09:30',
          ),
        )
        .toList();
    final int safeIndex = currentStageIndex.clamp(0, baseItems.length - 1);
    return List<JobCardTimelineItem>.generate(baseItems.length, (int index) {
      final JobCardTimelineItem item = baseItems[index];
      return JobCardTimelineItem(
        title: item.title,
        description: item.description,
        timestamp: item.timestamp,
        isCompleted: index <= safeIndex,
      );
    });
  }
}
