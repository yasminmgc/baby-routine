// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'baby.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Baby _$BabyFromJson(Map<String, dynamic> json) => Baby(
      id: json['id'] as String,
      name: json['name'] as String,
      birthDate: Baby._dateFromJson(json['birthDate'] as String),
      gender: json['gender'] as String?,
      initialWeightKg: (json['initialWeightKg'] as num?)?.toDouble(),
      initialHeightCm: (json['initialHeightCm'] as num?)?.toDouble(),
      allergies: json['allergies'] as String?,
      currentUserRole: json['currentUserRole'] as String,
    );

Map<String, dynamic> _$BabyToJson(Baby instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'birthDate': Baby._dateToJson(instance.birthDate),
      'gender': instance.gender,
      'initialWeightKg': instance.initialWeightKg,
      'initialHeightCm': instance.initialHeightCm,
      'allergies': instance.allergies,
      'currentUserRole': instance.currentUserRole,
    };

Caregiver _$CaregiverFromJson(Map<String, dynamic> json) => Caregiver(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
    );

Map<String, dynamic> _$CaregiverToJson(Caregiver instance) => <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'name': instance.name,
      'email': instance.email,
      'role': instance.role,
    };
