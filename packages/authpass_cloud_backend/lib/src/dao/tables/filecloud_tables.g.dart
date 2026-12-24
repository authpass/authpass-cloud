// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filecloud_tables.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CleanupStats _$CleanupStatsFromJson(Map<String, dynamic> json) =>
    _CleanupStats(
      timeMs: (json['timeMs'] as num).toInt(),
      count: (json['count'] as num).toInt(),
      versionSignificance: $enumDecode(
        _$VersionSignificanceEnumMap,
        json['versionSignificance'],
      ),
    );

Map<String, dynamic> _$CleanupStatsToJson(_CleanupStats instance) =>
    <String, dynamic>{
      'timeMs': instance.timeMs,
      'count': instance.count,
      'versionSignificance':
          _$VersionSignificanceEnumMap[instance.versionSignificance]!,
    };

const _$VersionSignificanceEnumMap = {
  VersionSignificance.firstOfHour: 'firstOfHour',
  VersionSignificance.firstOfDay: 'firstOfDay',
  VersionSignificance.firstOfWeek: 'firstOfWeek',
  VersionSignificance.firstOfMonth: 'firstOfMonth',
  VersionSignificance.firstOfQuarter: 'firstOfQuarter',
  VersionSignificance.firstOfYear: 'firstOfYear',
  VersionSignificance.firstVersion: 'firstVersion',
};

_CleanupStatsLog _$CleanupStatsLogFromJson(Map<String, dynamic> json) =>
    _CleanupStatsLog(
      timeMs: (json['timeMs'] as num).toInt(),
      cleanupCount: (json['cleanupCount'] as num).toInt(),
      cleanupStats: (json['cleanupStats'] as List<dynamic>)
          .map((e) => CleanupStats.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CleanupStatsLogToJson(_CleanupStatsLog instance) =>
    <String, dynamic>{
      'timeMs': instance.timeMs,
      'cleanupCount': instance.cleanupCount,
      'cleanupStats': instance.cleanupStats,
    };
