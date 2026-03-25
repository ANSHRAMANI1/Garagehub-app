class JobCardDetailsData {
  const JobCardDetailsData({
    required this.headingStatus,
    required this.elapsedTime,
    required this.progressLabel,
    required this.progressValue,
    required this.customerInfo,
    required this.vehicleInfo,
    required this.workDetails,
    required this.notes,
    required this.timeline,
    required this.partsInfo,
    required this.estimatedCost,
    this.suggestedRepairReason = '',
  });

  final String headingStatus;
  final String elapsedTime;
  final String progressLabel;
  final double progressValue;
  final List<DetailInfoRow> customerInfo;
  final List<DetailInfoRow> vehicleInfo;
  final WorkRequestedDetails workDetails;
  final List<JobCardNote> notes;
  final List<JobCardTimelineItem> timeline;
  final List<DetailInfoRow> partsInfo;
  final List<CostInfoRow> estimatedCost;
  final String suggestedRepairReason;
}

class DetailInfoRow {
  const DetailInfoRow({required this.label, required this.value});

  final String label;
  final String value;
}

class CostInfoRow {
  const CostInfoRow({
    required this.label,
    required this.value,
    this.isHighlighted = false,
  });

  final String label;
  final String value;
  final bool isHighlighted;
}

class WorkRequestedDetails {
  const WorkRequestedDetails({
    required this.serviceType,
    required this.serviceName,
    required this.complaint,
    required this.imageCount,
    this.imageUrls = const <String>[],
  });

  final String serviceType;
  final String serviceName;
  final String complaint;
  final int imageCount;
  final List<String> imageUrls;
}

class JobCardNote {
  const JobCardNote({required this.note, this.imagePath, this.createdLabel});

  final String note;
  final String? imagePath;
  final String? createdLabel;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'note': note,
      'imagePath': imagePath,
      'createdLabel': createdLabel,
    };
  }

  factory JobCardNote.fromJson(Map<String, dynamic> json) {
    return JobCardNote(
      note: json['note']?.toString() ?? '',
      imagePath: json['imagePath']?.toString(),
      createdLabel: json['createdLabel']?.toString(),
    );
  }
}

class JobCardTimelineItem {
  const JobCardTimelineItem({
    required this.title,
    required this.description,
    required this.timestamp,
    this.isCompleted = false,
  });

  final String title;
  final String description;
  final String timestamp;
  final bool isCompleted;
}
