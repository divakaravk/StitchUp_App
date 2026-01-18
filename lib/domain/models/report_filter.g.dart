// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_filter.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReportFilterImpl _$$ReportFilterImplFromJson(Map<String, dynamic> json) =>
    _$ReportFilterImpl(
      startDate: json['startDate'] == null
          ? null
          : DateTime.parse(json['startDate'] as String),
      endDate: json['endDate'] == null
          ? null
          : DateTime.parse(json['endDate'] as String),
      quickFilter:
          $enumDecodeNullable(
            _$ReportQuickFilterEnumMap,
            json['quickFilter'],
          ) ??
          ReportQuickFilter.currentMonth,
      customerId: json['customerId'] as String?,
      paymentMode: json['paymentMode'] as String?,
      orderStatus: json['orderStatus'] as String?,
    );

Map<String, dynamic> _$$ReportFilterImplToJson(_$ReportFilterImpl instance) =>
    <String, dynamic>{
      'startDate': instance.startDate?.toIso8601String(),
      'endDate': instance.endDate?.toIso8601String(),
      'quickFilter': _$ReportQuickFilterEnumMap[instance.quickFilter]!,
      'customerId': instance.customerId,
      'paymentMode': instance.paymentMode,
      'orderStatus': instance.orderStatus,
    };

const _$ReportQuickFilterEnumMap = {
  ReportQuickFilter.all: 'all',
  ReportQuickFilter.today: 'today',
  ReportQuickFilter.yesterday: 'yesterday',
  ReportQuickFilter.last7Days: 'last7Days',
  ReportQuickFilter.currentMonth: 'currentMonth',
  ReportQuickFilter.previousMonth: 'previousMonth',
  ReportQuickFilter.currentYear: 'currentYear',
  ReportQuickFilter.previousYear: 'previousYear',
  ReportQuickFilter.custom: 'custom',
};
