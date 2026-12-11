// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routine.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Routine _$RoutineFromJson(Map<String, dynamic> json) => Routine(
      id: json['id'] as String,
      babyId: json['babyId'] as String,
      activityType: json['activityType'] as String,
      intervalMinutes: (json['intervalMinutes'] as num?)?.toInt(),
      defaultStartTime: json['defaultStartTime'] as String?,
      active: json['active'] as bool,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$RoutineToJson(Routine instance) => <String, dynamic>{
      'id': instance.id,
      'babyId': instance.babyId,
      'activityType': instance.activityType,
      'intervalMinutes': instance.intervalMinutes,
      'defaultStartTime': instance.defaultStartTime,
      'active': instance.active,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
