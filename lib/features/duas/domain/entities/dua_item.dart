import 'package:equatable/equatable.dart';

enum DuaCategoryType {
  all('all', 'duas_cat_all'),
  quranic('quranic', 'duas_cat_quranic'),
  prophetic('prophetic', 'duas_cat_prophetic'),
  situational('situational', 'duas_cat_situational'),
  familyRuqyah('family_ruqyah', 'duas_cat_family');

  final String id;
  final String labelKey;

  const DuaCategoryType(this.id, this.labelKey);

  static DuaCategoryType fromId(String raw) {
    return DuaCategoryType.values.firstWhere(
      (c) => c.id == raw,
      orElse: () => DuaCategoryType.all,
    );
  }
}

class DuaItem extends Equatable {
  final String id;
  final String categoryId;
  final String titleAr;
  final String titleEn;
  final String arabicText;
  final String fadlAr;
  final String fadlEn;
  final String referenceAr;
  final String referenceEn;
  final int recommendedCount;

  const DuaItem({
    required this.id,
    required this.categoryId,
    required this.titleAr,
    required this.titleEn,
    required this.arabicText,
    required this.fadlAr,
    required this.fadlEn,
    required this.referenceAr,
    required this.referenceEn,
    this.recommendedCount = 1,
  });

  factory DuaItem.fromJson(Map<String, dynamic> json) {
    return DuaItem(
      id: json['id']?.toString() ?? '',
      categoryId: json['category']?.toString() ?? 'quranic',
      titleAr: json['titleAr']?.toString() ?? '',
      titleEn: json['titleEn']?.toString() ?? '',
      arabicText: json['arabicText']?.toString() ?? '',
      fadlAr: json['fadlAr']?.toString() ?? '',
      fadlEn: json['fadlEn']?.toString() ?? '',
      referenceAr: json['referenceAr']?.toString() ?? '',
      referenceEn: json['referenceEn']?.toString() ?? '',
      recommendedCount: (json['recommendedCount'] as num?)?.toInt() ?? 1,
    );
  }

  String titleFor(String lang) => lang == 'ar' ? titleAr : titleEn;
  String fadlFor(String lang) => lang == 'ar' ? fadlAr : fadlEn;
  String referenceFor(String lang) => lang == 'ar' ? referenceAr : referenceEn;

  @override
  List<Object?> get props => [
        id,
        categoryId,
        titleAr,
        titleEn,
        arabicText,
        fadlAr,
        fadlEn,
        referenceAr,
        referenceEn,
        recommendedCount,
      ];
}
