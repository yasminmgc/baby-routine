// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checklist_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChecklistItem _$ChecklistItemFromJson(Map<String, dynamic> json) =>
    ChecklistItem(
      type: json['type'] as String,
      routineId: json['routineId'] as String?,
      activityType: json['activityType'] as String?,
      scheduledTime: json['scheduledTime'] as String?,
      eventType: json['eventType'] as String?,
      status: json['status'] as String,
      eventId: json['eventId'] as String?,
      occurredAt: json['occurredAt'] as String?,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$ChecklistItemToJson(ChecklistItem instance) =>
    <String, dynamic>{
      'type': instance.type,
      'routineId': instance.routineId,
      'activityType': instance.activityType,
      'scheduledTime': instance.scheduledTime,
      'eventType': instance.eventType,
      'status': instance.status,
      'eventId': instance.eventId,
      'occurredAt': instance.occurredAt,
      'notes': instance.notes,
    };

ChecklistResponse _$ChecklistResponseFromJson(Map<String, dynamic> json) =>
    ChecklistResponse(
      date: json['date'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ChecklistResponseToJson(ChecklistResponse instance) =>
    <String, dynamic>{
      'date': instance.date,
      'items': instance.items,
    };
