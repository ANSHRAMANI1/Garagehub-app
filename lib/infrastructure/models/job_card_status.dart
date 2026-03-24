enum JobCardStatus {
  jobCardCreated,
  diagnosisStarted,
  sentForApproval,
  estimationDeclined,
  estimateApproved,
  workInProgress,
  testing,
  completed,
}

extension JobCardStatusX on JobCardStatus {
  String get value {
    switch (this) {
      case JobCardStatus.jobCardCreated:
        return 'job_card_created';
      case JobCardStatus.diagnosisStarted:
        return 'diagnosis_started';
      case JobCardStatus.sentForApproval:
        return 'sent_for_approval';
      case JobCardStatus.estimationDeclined:
        return 'estimation_declined';
      case JobCardStatus.estimateApproved:
        return 'estimate_approved';
      case JobCardStatus.workInProgress:
        return 'work_in_progress';
      case JobCardStatus.testing:
        return 'testing';
      case JobCardStatus.completed:
        return 'completed';
    }
  }

  String get label {
    switch (this) {
      case JobCardStatus.jobCardCreated:
        return 'Job Card Created';
      case JobCardStatus.diagnosisStarted:
        return 'Diagnosis Started';
      case JobCardStatus.sentForApproval:
        return 'Sent for Approval';
      case JobCardStatus.estimationDeclined:
        return 'Estimation Declined';
      case JobCardStatus.estimateApproved:
        return 'Estimate Approved';
      case JobCardStatus.workInProgress:
        return 'Work In Progress';
      case JobCardStatus.testing:
        return 'Testing';
      case JobCardStatus.completed:
        return 'Completed';
    }
  }

  double get progressValue {
    switch (this) {
      case JobCardStatus.jobCardCreated:
        return 0.15;
      case JobCardStatus.diagnosisStarted:
        return 0.3;
      case JobCardStatus.sentForApproval:
      case JobCardStatus.estimationDeclined:
        return 0.45;
      case JobCardStatus.estimateApproved:
        return 0.6;
      case JobCardStatus.workInProgress:
        return 0.75;
      case JobCardStatus.testing:
        return 0.9;
      case JobCardStatus.completed:
        return 1;
    }
  }

  String get progressLabel {
    switch (this) {
      case JobCardStatus.jobCardCreated:
        return 'New';
      case JobCardStatus.diagnosisStarted:
        return 'Diag';
      case JobCardStatus.sentForApproval:
        return 'Wait';
      case JobCardStatus.estimationDeclined:
        return 'Hold';
      case JobCardStatus.estimateApproved:
        return 'Ok';
      case JobCardStatus.workInProgress:
        return 'Work';
      case JobCardStatus.testing:
        return 'Test';
      case JobCardStatus.completed:
        return 'Done';
    }
  }

  int get timelineStageIndex {
    switch (this) {
      case JobCardStatus.jobCardCreated:
        return 0;
      case JobCardStatus.diagnosisStarted:
        return 1;
      case JobCardStatus.sentForApproval:
      case JobCardStatus.estimationDeclined:
      case JobCardStatus.estimateApproved:
        return 2;
      case JobCardStatus.workInProgress:
        return 3;
      case JobCardStatus.testing:
        return 4;
      case JobCardStatus.completed:
        return 5;
    }
  }

  bool get canMechanicManageDiagnosis {
    return this == JobCardStatus.jobCardCreated ||
        this == JobCardStatus.diagnosisStarted;
  }

  bool get canMechanicManageRepair {
    return this == JobCardStatus.estimateApproved ||
        this == JobCardStatus.workInProgress;
  }

  bool get needsCustomerDecision {
    return this == JobCardStatus.sentForApproval;
  }

  static JobCardStatus fromValue(String? rawStatus) {
    final String normalized = (rawStatus ?? '').trim().toLowerCase();
    switch (normalized) {
      case 'job_card_created':
      case 'job card created':
      case 'new':
      case 'pending':
        return JobCardStatus.jobCardCreated;
      case 'diagnosis_started':
      case 'diagnosis started':
      case 'diagnosis':
        return JobCardStatus.diagnosisStarted;
      case 'sent_for_approval':
      case 'sent for approval':
      case 'approval required':
      case 'waiting for approval':
        return JobCardStatus.sentForApproval;
      case 'estimation_declined':
      case 'estimation declined':
      case 'declined':
      case 'rejected':
        return JobCardStatus.estimationDeclined;
      case 'estimate_approved':
      case 'estimate approved':
      case 'approved':
        return JobCardStatus.estimateApproved;
      case 'work_in_progress':
      case 'work in progress':
      case 'repairing':
      case 'on working':
        return JobCardStatus.workInProgress;
      case 'testing':
      case 'quality check':
        return JobCardStatus.testing;
      case 'completed':
      case 'ready for pickup':
        return JobCardStatus.completed;
      default:
        return JobCardStatus.jobCardCreated;
    }
  }
}
