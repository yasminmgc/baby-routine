// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SleepReportItem _$SleepReportItemFromJson(Map<String, dynamic> json) =>
    SleepReportItem(
      date: json['date'] as String,
      totalDurationMin: (json['totalDurationMin'] as num).toDouble(),
      eventsCount: (json['eventsCount'] as num).toInt(),
    );

Map<String, dynamic> _$SleepReportItemToJson(SleepReportItem instance) =>
    <String, dynamic>{
      'date': instance.date,
      'totalDurationMin': instance.totalDurationMin,
      'eventsCount': instance.eventsCount,
    };

FeedingReportItem _$FeedingReportItemFromJson(Map<String, dynamic> json) =>
    FeedingReportItem(
      date: json['date'] as String,
      bottle: (json['bottle'] as num).toInt(),
      breast: (json['breast'] as num).toInt(),
      solids: (json['solids'] as num).toInt(),
    );

Map<String, dynamic> _$FeedingReportItemToJson(FeedingReportItem instance) =>
    <String, dynamic>{
      'date': instance.date,
      'bottle': instance.bottle,
      'breast': instance.breast,
      'solids': instance.solids,
    };

DiapersReportItem _$DiapersReportItemFromJson(Map<String, dynamic> json) =>
    DiapersReportItem(
      date: json['date'] as String,
      pee: (json['pee'] as num).toInt(),
      poop: (json['poop'] as num).toInt(),
      both: (json['both'] as num).toInt(),
    );

Map<String, dynamic> _$DiapersReportItemToJson(DiapersReportItem instance) =>
    <String, dynamic>{
      'date': instance.date,
      'pee': instance.pee,
      'poop': instance.poop,
      'both': instance.both,
    };

GrowthReportItem _$GrowthReportItemFromJson(Map<String, dynamic> json) =>
    GrowthReportItem(
      id: json['id'] as String,
      measuredAt: DateTime.parse(json['measuredAt'] as String),
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      headCircumferenceCm: (json['headCircumferenceCm'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$GrowthReportItemToJson(GrowthReportItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'measuredAt': instance.measuredAt.toIso8601String(),
      'weightKg': instance.weightKg,
      'heightCm': instance.heightCm,
      'headCircumferenceCm': instance.headCircumferenceCm,
    };

MedicationReportItem _$MedicationReportItemFromJson(
        Map<String, dynamic> json) =>
    MedicationReportItem(
      id: json['id'] as String,
      occurredAt: json['occurredAt'] == null
          ? null
          : DateTime.parse(json['occurredAt'] as String),
      medicationName: json['medicationName'] as String,
      dose: json['dose'] as String,
      reason: json['reason'] as String?,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$MedicationReportItemToJson(
        MedicationReportItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'occurredAt': instance.occurredAt?.toIso8601String(),
      'medicationName': instance.medicationName,
      'dose': instance.dose,
      'reason': instance.reason,
      'notes': instance.notes,
    };
