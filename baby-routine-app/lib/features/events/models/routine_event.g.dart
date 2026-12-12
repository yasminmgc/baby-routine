// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routine_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoutineEvent _$RoutineEventFromJson(Map<String, dynamic> json) => RoutineEvent(
      id: json['id'] as String,
      eventType: json['eventType'] as String,
      scheduledAt: json['scheduledAt'] == null
          ? null
          : DateTime.parse(json['scheduledAt'] as String),
      occurredAt: json['occurredAt'] == null
          ? null
          : DateTime.parse(json['occurredAt'] as String),
      status: json['status'] as String,
      details: json['details'] as Map<String, dynamic>?,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$RoutineEventToJson(RoutineEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'eventType': instance.eventType,
      'scheduledAt': instance.scheduledAt?.toIso8601String(),
      'occurredAt': instance.occurredAt?.toIso8601String(),
      'status': instance.status,
      'details': instance.details,
      'notes': instance.notes,
    };
