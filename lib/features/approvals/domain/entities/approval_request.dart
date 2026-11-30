/// أنواع طلبات الموافقة
enum ApprovalType {
  discount, // خصم
  productReturn, // إرجاع منتج
  transactionCancel, // إلغاء معاملة
  largeTransaction, // معاملة كبيرة
  priceAdjustment, // تعديل سعر
  specialPermission, // صلاحيات خاصة
  creditLimitOverride, // تجاوز حد الائتمان
}

/// حالات طلب الموافقة
enum ApprovalStatus {
  pending, // معلق
  approved, // معتمد
  rejected, // مرفوض
  inReview, // قيد المراجعة
  unknown; // غير مؤكد

  String get displayName {
    switch (this) {
      case ApprovalStatus.pending:
        return 'معلق';
      case ApprovalStatus.approved:
        return 'معتمد';
      case ApprovalStatus.rejected:
        return 'مرفوض';
      case ApprovalStatus.inReview:
        return 'قيد المراجعة';
      case ApprovalStatus.unknown:
        return 'غير مؤكد';
    }
  }

  static ApprovalStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return ApprovalStatus.pending;
      case 'approved':
        return ApprovalStatus.approved;
      case 'rejected':
        return ApprovalStatus.rejected;
      case 'in_review':
      case 'inreview':
        return ApprovalStatus.inReview;
      case 'unknown':
        return ApprovalStatus.unknown;
      default:
        return ApprovalStatus.pending;
    }
  }
}

/// أولويات طلب الموافقة
enum ApprovalPriority {
  normal, // عادي
  medium, // متوسط
  high, // عالي
  urgent, // عاجل
}

/// طلب الموافقة
class ApprovalRequest {
  final String id;
  final String requesterId;
  final String requesterName;
  final ApprovalType type;
  final ApprovalStatus status;
  final ApprovalPriority priority;
  final String title;
  final String description;
  final Map<String, dynamic> details;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String? reviewerId;
  final String? reviewerName;
  final String? reviewNotes;
  final List<String> attachments;
  final int version;

  const ApprovalRequest({
    required this.id,
    required this.requesterId,
    required this.requesterName,
    required this.type,
    required this.status,
    required this.priority,
    required this.title,
    required this.description,
    required this.details,
    required this.createdAt,
    this.reviewedAt,
    this.reviewerId,
    this.reviewerName,
    this.reviewNotes,
    this.attachments = const [],
    this.version = 1,
  });

  ApprovalRequest copyWith({
    String? id,
    String? requesterId,
    String? requesterName,
    ApprovalType? type,
    ApprovalStatus? status,
    ApprovalPriority? priority,
    String? title,
    String? description,
    Map<String, dynamic>? details,
    DateTime? createdAt,
    DateTime? reviewedAt,
    String? reviewerId,
    String? reviewerName,
    String? reviewNotes,
    List<String>? attachments,
    int? version,
  }) {
    return ApprovalRequest(
      id: id ?? this.id,
      requesterId: requesterId ?? this.requesterId,
      requesterName: requesterName ?? this.requesterName,
      type: type ?? this.type,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      title: title ?? this.title,
      description: description ?? this.description,
      details: details ?? this.details,
      createdAt: createdAt ?? this.createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewerId: reviewerId ?? this.reviewerId,
      reviewerName: reviewerName ?? this.reviewerName,
      reviewNotes: reviewNotes ?? this.reviewNotes,
      attachments: attachments ?? this.attachments,
      version: version ?? this.version,
    );
  }

  factory ApprovalRequest.fromJson(Map<String, dynamic> json) {
    return ApprovalRequest(
      id: json['id'] as String,
      requesterId: json['requester_id'] as String,
      requesterName: json['requester_name'] as String,
      type: _parseApprovalType(json['type'] as String),
      status: ApprovalStatus.fromString(json['status'] as String),
      priority: _parseApprovalPriority(json['priority'] as String? ?? 'normal'),
      title: json['title'] as String,
      description: json['description'] as String,
      details:
          (json['metadata'] ?? json['details'] ?? {}) as Map<String, dynamic>,
      createdAt: DateTime.parse(json['created_at'] as String),
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.parse(json['reviewed_at'] as String)
          : null,
      reviewerId: json['reviewer_id'] as String?,
      reviewerName: json['reviewer_name'] as String?,
      reviewNotes: json['review_notes'] as String?,
      attachments:
          (json['attachments'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      version: json['version'] as int? ?? 1,
    );
  }

  static ApprovalType _parseApprovalType(String type) {
    switch (type) {
      case 'discount':
        return ApprovalType.discount;
      case 'productReturn':
      case 'product_return':
        return ApprovalType.productReturn;
      case 'transactionCancel':
      case 'transaction_cancel':
        return ApprovalType.transactionCancel;
      case 'largeTransaction':
      case 'large_transaction':
        return ApprovalType.largeTransaction;
      case 'priceAdjustment':
      case 'price_adjustment':
      case 'price_override':
        return ApprovalType.priceAdjustment;
      case 'specialPermission':
      case 'special_permission':
        return ApprovalType.specialPermission;
      case 'creditLimitOverride':
      case 'credit_limit_override':
        return ApprovalType.creditLimitOverride;
      default:
        return ApprovalType.discount;
    }
  }

  static ApprovalPriority _parseApprovalPriority(String priority) {
    switch (priority.toLowerCase()) {
      case 'normal':
        return ApprovalPriority.normal;
      case 'medium':
        return ApprovalPriority.medium;
      case 'high':
        return ApprovalPriority.high;
      case 'urgent':
        return ApprovalPriority.urgent;
      default:
        return ApprovalPriority.normal;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requester_id': requesterId,
      'requester_name': requesterName,
      'type': type.name,
      'status': status.name,
      'priority': priority.name,
      'title': title,
      'description': description,
      'details': details,
      'created_at': createdAt.toIso8601String(),
      'reviewed_at': reviewedAt?.toIso8601String(),
      'reviewer_id': reviewerId,
      'reviewer_name': reviewerName,
      'review_notes': reviewNotes,
      'attachments': attachments,
      'version': version,
    };
  }
}
