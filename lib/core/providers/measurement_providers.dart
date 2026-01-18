import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/measurement.dart';
import '../../domain/models/chudi_measurement.dart';
import '../../domain/models/blouse_measurement.dart';
import '../../domain/models/maxi_measurement.dart';
import 'supabase_provider.dart';

final customerMeasurementsProvider = FutureProvider.family<List<Measurement>, String>(
  (ref, customerId) async {
    final service = ref.watch(supabaseServiceProvider);
    return await service.getMeasurements(customerId);
  },
);

final customerMeasurementSummariesProvider =
    FutureProvider.family<List<MeasurementSummary>, String>(
  (ref, customerId) async {
    final service = ref.watch(supabaseServiceProvider);
    return await service.getMeasurementSummaries(customerId);
  },
);

final measurementProvider = FutureProvider.family<Measurement?, String>(
  (ref, measurementId) async {
    final service = ref.watch(supabaseServiceProvider);
    return await service.getMeasurement(measurementId);
  },
);

final chudiMeasurementProvider = FutureProvider.family<ChudiMeasurement?, String>(
  (ref, measurementId) async {
    final service = ref.watch(supabaseServiceProvider);
    return await service.getChudiMeasurement(measurementId);
  },
);

final blouseMeasurementProvider = FutureProvider.family<BlouseMeasurement?, String>(
  (ref, measurementId) async {
    final service = ref.watch(supabaseServiceProvider);
    return await service.getBlouseMeasurement(measurementId);
  },
);

final maxiMeasurementProvider = FutureProvider.family<MaxiMeasurement?, String>(
  (ref, measurementId) async {
    final service = ref.watch(supabaseServiceProvider);
    return await service.getMaxiMeasurement(measurementId);
  },
);

