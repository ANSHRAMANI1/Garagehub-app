import 'package:get/get.dart';
import 'package:garage_hub/UI/screens/home_section_customer/home_controller_customer.dart';
import 'package:garage_hub/UI/screens/home_section_mechanic/home_controller_mechanic.dart';
import 'package:garage_hub/UI/screens/job_card_details_section/job_card_details_models.dart';
import 'package:garage_hub/infrastructure/commons/constants/app_constants.dart';
import 'package:garage_hub/infrastructure/models/job_card_creation_model.dart';

class VehicleHistoryEntry {
  final String jobId;
  final String status;
  final String vehicleNumber;
  final String vehicleModel;
  final String fuelType;
  final String garageName;
  final String date;

  VehicleHistoryEntry({
    required this.jobId,
    required this.status,
    required this.vehicleNumber,
    required this.vehicleModel,
    required this.fuelType,
    required this.garageName,
    required this.date,
  });
}

class VehicleServiceHistoryController extends GetxController {
  final List<CustomerVehicleCard> currentVehicles = <CustomerVehicleCard>[];
  final List<VehicleHistoryEntry> serviceHistory = <VehicleHistoryEntry>[];

  @override
  void onInit() {
    super.onInit();
    _loadDemoData();
  }

  void _loadDemoData() {
    currentVehicles
      ..clear()
      ..add(
        CustomerVehicleCard(
          jobCard: JobCardCreationModel(),
          jobId: 'JC-10231',
          status: AppConstants.pendingStatusText.tr,
          vehicleNumber: 'GJ 01 AB 1234',
          vehicleModel: 'Maruti Swift',
          fuelType: 'Petrol',
          currentStageIndex: 1,
        ),
      );

    serviceHistory
      ..clear()
      ..addAll(
        <VehicleHistoryEntry>[
          VehicleHistoryEntry(
            jobId: 'JC-10231',
            status: AppConstants.completedStatusText.tr,
            vehicleNumber: 'GJ 01 AB 1234',
            vehicleModel: 'Maruti Swift',
            fuelType: 'Petrol',
            garageName: 'shree auto garage',
            date: '11 Apr 2024',
          ),
          VehicleHistoryEntry(
            jobId: 'JC-10231',
            status: AppConstants.completedStatusText.tr,
            vehicleNumber: 'GJ 01 AB 1234',
            vehicleModel: 'Maruti Swift',
            fuelType: 'Petrol',
            garageName: 'shree auto garage',
            date: '11 Apr 2024',
          ),
          VehicleHistoryEntry(
            jobId: 'JC-10231',
            status: AppConstants.completedStatusText.tr,
            vehicleNumber: 'GJ 01 AB 1234',
            vehicleModel: 'Maruti Swift',
            fuelType: 'Petrol',
            garageName: 'shree auto garage',
            date: '11 Apr 2024',
          ),
        ],
      );
  }

  JobCard buildJobCardFromCurrent(CustomerVehicleCard card) {
    return JobCard(
      jobId: card.jobId,
      status: card.status,
      customerName: 'Ravi Patel',
      vehicleNumber: card.vehicleNumber,
      price: '₹ 700.00',
      date: '11 Apr 2024',
      imageUrl: '',
      details: _buildJobCardDetails(
        vehicleNumber: card.vehicleNumber,
        vehicleModel: card.vehicleModel,
        fuelType: card.fuelType,
        currentStageIndex: card.currentStageIndex,
      ),
    );
  }

  JobCard buildJobCardFromHistory(VehicleHistoryEntry entry) {
    final int stageIndex = _stageIndexFromStatus(entry.status);
    return JobCard(
      jobId: entry.jobId,
      status: entry.status,
      customerName: 'Ravi Patel',
      vehicleNumber: entry.vehicleNumber,
      price: '₹ 700.00',
      date: entry.date,
      imageUrl: '',
      details: _buildJobCardDetails(
        vehicleNumber: entry.vehicleNumber,
        vehicleModel: entry.vehicleModel,
        fuelType: entry.fuelType,
        currentStageIndex: stageIndex,
      ),
    );
  }

  JobCardDetailsData _buildJobCardDetails({
    required String vehicleNumber,
    required String vehicleModel,
    required String fuelType,
    required int currentStageIndex,
  }) {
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
      vehicleInfo: <DetailInfoRow>[
        const DetailInfoRow(label: 'Brand name', value: 'Maruti Suzuki'),
        const DetailInfoRow(label: 'Vehicle type', value: 'Sedan'),
        DetailInfoRow(label: 'Vehicle no.', value: vehicleNumber),
        DetailInfoRow(label: 'Fuel type', value: fuelType),
        DetailInfoRow(label: 'Vehicle make', value: vehicleModel),
        const DetailInfoRow(label: 'Year of Manufacture', value: '2018'),
      ],
      workDetails: const WorkRequestedDetails(
        serviceType: 'Comprehensive',
        serviceName: 'Brake System Inspection and Repair',
        complaint:
            'Replace Front Brake Pads and Rotors (Severe wear detected). Inspect and Bleed Brake Fluid',
        imageCount: 2,
      ),
      notes: const <JobCardNote>[],
      timeline: _buildTimelineItems(currentStageIndex),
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
    const List<JobCardTimelineItem> baseItems = <JobCardTimelineItem>[
      JobCardTimelineItem(
        title: 'Job Card Created',
        description: 'Customer drop-off and initial write-up.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Diagnosis Started',
        description: 'Vehicle moved to Bay 3.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Estimate Approved',
        description: 'Customer called and approved \$674.10 estimate.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Work In Progress',
        description: 'Old components removed; new parts installation began.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Completed',
        description: 'Test drive complete; all systems green.',
        timestamp: '2025-12-09 / 09:30',
      ),
      JobCardTimelineItem(
        title: 'Ready for Pickup',
        description: 'Vehicle cleaned and parked in pickup area.',
        timestamp: '2025-12-09 / 09:30',
      ),
    ];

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

  int _stageIndexFromStatus(String status) {
    final String normalized = status.trim().toLowerCase();
    if (normalized.contains('ready')) {
      return 5;
    }
    if (normalized.contains('completed')) {
      return 4;
    }
    if (normalized.contains('work') ||
        normalized.contains('repair') ||
        normalized.contains('working')) {
      return 3;
    }
    if (normalized.contains('approve')) {
      return 2;
    }
    if (normalized.contains('diagnosis')) {
      return 1;
    }
    return 0;
  }
}
