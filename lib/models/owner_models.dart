import 'package:flutter/foundation.dart';
import 'spa_models.dart';

/// Bộ phân bổ giảm giá theo tỷ trọng + xử lý đồng lẻ khớp tổng tuyệt đối (QD22 / NT44 / NT45)
abstract final class SpaRevenueAllocator {
  /// Phân bổ [totalDiscount] vào các dòng dịch vụ theo tỷ trọng [grossAmounts].
  /// Đảm bảo tổng các dòng sau phân bổ == sum(grossAmounts) - totalDiscount (khớp đến từng đồng!).
  static List<int> allocateNetAmounts({
    required List<int> grossAmounts,
    required int totalDiscount,
  }) {
    if (grossAmounts.isEmpty) return const [];
    final totalGross = grossAmounts.fold<int>(0, (s, v) => s + v);
    if (totalGross <= 0 || totalDiscount <= 0) {
      return List<int>.from(grossAmounts);
    }
    final clampedDiscount = totalDiscount.clamp(0, totalGross);
    final allocatedDiscounts = <int>[];
    var assigned = 0;
    for (var i = 0; i < grossAmounts.length; i++) {
      if (i == grossAmounts.length - 1) {
        allocatedDiscounts.add(clampedDiscount - assigned);
      } else {
        final share = (clampedDiscount * grossAmounts[i] / totalGross).floor();
        allocatedDiscounts.add(share);
        assigned += share;
      }
    }
    return [
      for (var i = 0; i < grossAmounts.length; i++)
        (grossAmounts[i] - allocatedDiscounts[i]).clamp(0, grossAmounts[i]),
    ];
  }
}

/// Một dòng doanh thu đã phân bổ gắn chặt vào Bill nguồn (dùng chung cho cả 2 chiều Chi nhánh & Dịch vụ — NT44)
@immutable
class OwnerRevenueAllocationLine {
  const OwnerRevenueAllocationLine({
    required this.id,
    required this.billCode,
    required this.date,
    required this.weekIndex, // 1..5 trong tháng
    required this.branchId,
    required this.serviceCode,
    required this.serviceName,
    required this.customerName,
    required this.grossAmount,
    required this.allocatedDiscount,
    required this.netAllocatedAmount,
    required this.billTotalNet,
    required this.paymentMethod,
    this.depositAmount = 0,
    this.refundAmount = 0,
  });

  final String id;
  final String billCode;
  final DateTime date;
  final int weekIndex;
  final String branchId;
  final String serviceCode;
  final String serviceName;
  final String customerName;
  final int grossAmount;
  final int allocatedDiscount;
  final int netAllocatedAmount;
  final int billTotalNet;
  final String paymentMethod;
  final int depositAmount;
  final int refundAmount;
}

/// Lịch sử quyết định duyệt / hậu kiểm của Chủ Spa (LS.png)
@immutable
class OwnerDecisionHistoryItem {
  const OwnerDecisionHistoryItem({
    required this.id,
    required this.code,
    required this.branchId,
    required this.category, // 'Nhập hàng' | 'Nhân sự' | 'Hóa đơn'
    required this.title,
    required this.proposerLabel,
    required this.resultLabel, // 'Đã duyệt' | 'Đã từ chối' | 'Lý do hợp lệ'
    required this.isApproved,
    required this.decidedAt,
    required this.summaryDetail,
    required this.timeline,
    this.note,
  });

  final String id;
  final String code;
  final String branchId;
  final String category;
  final String title;
  final String proposerLabel;
  final String resultLabel;
  final bool isApproved;
  final DateTime decidedAt;
  final String summaryDetail;
  final List<String> timeline;
  final String? note;
}

/// Hồ sơ khách hàng toàn spa cho Chủ Spa (khachhang.png)
@immutable
class CustomerProfileRecord {
  const CustomerProfileRecord({
    required this.id,
    required this.fullName,
    required this.initials,
    required this.phone,
    required this.branchId,
    required this.isVip,
    required this.isMember,
    required this.visitCount,
    required this.totalSpent,
    required this.lastVisitDate,
    this.memberCode,
    this.memberPackage,
    this.memberStartDate,
    this.memberExpiryDate,
    this.remainingBenefits = const [],
  });

  final String id;
  final String fullName;
  final String initials;
  final String phone;
  final String branchId;
  final bool isVip;
  final bool isMember;
  final int visitCount;
  final int totalSpent;
  final DateTime lastVisitDate;
  final String? memberCode;
  final String? memberPackage;
  final DateTime? memberStartDate;
  final DateTime? memberExpiryDate;
  final List<String> remainingBenefits;
}

/// Lịch sử thay đổi danh mục dịch vụ / chi nhánh / hồ sơ nhân sự (dv.png, chinhanh.png, nhansu2.png)
@immutable
class OwnerChangeHistoryLog {
  const OwnerChangeHistoryLog({
    required this.id,
    required this.domain, // 'service' | 'branch' | 'staff' | 'tax'
    required this.targetId,
    required this.actionLabel,
    required this.actorName,
    required this.timestamp,
    required this.effectiveDateLabel,
    required this.summary,
    this.beforeSummary,
    this.afterSummary,
    this.reason,
  });

  final String id;
  final String domain;
  final String targetId;
  final String actionLabel;
  final String actorName;
  final DateTime timestamp;
  final String effectiveDateLabel;
  final String summary;
  final String? beforeSummary;
  final String? afterSummary;
  final String? reason;
}

/// Thông tin đăng ký kinh doanh & thuế (taichinhvathue.png bước 5)
@immutable
class TaxBusinessProfile {
  const TaxBusinessProfile({
    required this.businessName,
    required this.taxCode,
    required this.address,
    required this.contactEmail,
    required this.invoiceIdentity,
    required this.effectiveDateLabel,
    required this.linkedBranches,
    required this.lastEditSummary,
  });

  final String businessName;
  final String taxCode;
  final String address;
  final String contactEmail;
  final String invoiceIdentity;
  final String effectiveDateLabel;
  final Map<String, bool> linkedBranches;
  final String lastEditSummary;

  String get maskedTaxCode {
    if (taxCode.length <= 4) return taxCode;
    return '${taxCode.substring(0, 3)}${'•' * (taxCode.length - 3)}';
  }

  TaxBusinessProfile copyWith({
    String? businessName,
    String? taxCode,
    String? address,
    String? contactEmail,
    String? invoiceIdentity,
    String? effectiveDateLabel,
    Map<String, bool>? linkedBranches,
    String? lastEditSummary,
  }) {
    return TaxBusinessProfile(
      businessName: businessName ?? this.businessName,
      taxCode: taxCode ?? this.taxCode,
      address: address ?? this.address,
      contactEmail: contactEmail ?? this.contactEmail,
      invoiceIdentity: invoiceIdentity ?? this.invoiceIdentity,
      effectiveDateLabel: effectiveDateLabel ?? this.effectiveDateLabel,
      linkedBranches: linkedBranches ?? this.linkedBranches,
      lastEditSummary: lastEditSummary ?? this.lastEditSummary,
    );
  }
}

/// Mở rộng quản trị trạng thái dịch vụ cho Chủ Spa (Đang bán / Ngừng bán — dv.png)
@immutable
class OwnerServiceMeta {
  const OwnerServiceMeta({
    required this.service,
    required this.branchIds,
    required this.bedTypeLabel,
    required this.requiredSkill,
    required this.maxGuests,
    required this.isActive,
  });

  final ServiceCatalogItem service;
  final List<String> branchIds;
  final String bedTypeLabel;
  final String requiredSkill;
  final int maxGuests;
  final bool isActive;

  OwnerServiceMeta copyWith({
    ServiceCatalogItem? service,
    List<String>? branchIds,
    String? bedTypeLabel,
    String? requiredSkill,
    int? maxGuests,
    bool? isActive,
  }) {
    return OwnerServiceMeta(
      service: service ?? this.service,
      branchIds: branchIds ?? this.branchIds,
      bedTypeLabel: bedTypeLabel ?? this.bedTypeLabel,
      requiredSkill: requiredSkill ?? this.requiredSkill,
      maxGuests: maxGuests ?? this.maxGuests,
      isActive: isActive ?? this.isActive,
    );
  }
}
