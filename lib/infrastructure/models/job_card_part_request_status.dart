enum JobCardPartRequestStatus {
  none,
  requested,
  approved,
}

extension JobCardPartRequestStatusX on JobCardPartRequestStatus {
  String get value {
    switch (this) {
      case JobCardPartRequestStatus.none:
        return 'none';
      case JobCardPartRequestStatus.requested:
        return 'requested';
      case JobCardPartRequestStatus.approved:
        return 'approved';
    }
  }

  String get label {
    switch (this) {
      case JobCardPartRequestStatus.none:
        return 'None';
      case JobCardPartRequestStatus.requested:
        return 'Requested';
      case JobCardPartRequestStatus.approved:
        return 'Approved';
    }
  }

  static JobCardPartRequestStatus fromValue(String? rawStatus) {
    final String normalized = (rawStatus ?? '').trim().toLowerCase();
    switch (normalized) {
      case 'requested':
      case 'pending':
      case 'sent':
        return JobCardPartRequestStatus.requested;
      case 'approved':
      case 'complete':
      case 'completed':
        return JobCardPartRequestStatus.approved;
      default:
        return JobCardPartRequestStatus.none;
    }
  }
}
