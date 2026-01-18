import '../models/measurement_field.dart';
import '../models/measurement.dart';

class MeasurementConfig {
  static List<MeasurementField> getChudiFields() {
    return [
      // Top measurements
      const MeasurementField(
        key: 'topLength',
        label: 'Length',
        category: 'Top',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'chest',
        label: 'Chest',
        category: 'Top',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'hip',
        label: 'Hip',
        category: 'Top',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'waist',
        label: 'Waist',
        category: 'Top',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'sleeveLength',
        label: 'Sleeve Length',
        category: 'Top',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'armHole',
        label: 'Arm Hole',
        category: 'Top',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'capHeight',
        label: 'Cap Height',
        category: 'Top',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'frontNeck',
        label: 'Front Neck',
        category: 'Top',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'backNeck',
        label: 'Back Neck',
        category: 'Top',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'shoulder',
        label: 'Shoulder',
        category: 'Top',
        isRequired: true,
      ),
      // Pant measurements
      const MeasurementField(
        key: 'pantLength',
        label: 'Length',
        category: 'Pant',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'pantWaist',
        label: 'Waist',
        category: 'Pant',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'pantBottomRound',
        label: 'Bottom Round',
        category: 'Pant',
        isRequired: true,
      ),
    ];
  }

  static List<MeasurementField> getBlouseFields() {
    return [
      const MeasurementField(
        key: 'height',
        label: 'Height',
        category: 'Blouse',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'chest',
        label: 'Chest',
        category: 'Blouse',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'hip',
        label: 'Hip',
        category: 'Blouse',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'sleeveLength',
        label: 'Sleeve Length',
        category: 'Blouse',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'armHole',
        label: 'Arm Hole',
        category: 'Blouse',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'bottomRound',
        label: 'Bottom Round',
        category: 'Blouse',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'capHeight',
        label: 'Cap Height',
        category: 'Blouse',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'neckFront',
        label: 'Neck Front',
        category: 'Blouse',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'neckBack',
        label: 'Neck Back',
        category: 'Blouse',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'neckWidth',
        label: 'Neck Width',
        category: 'Blouse',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'shoulder',
        label: 'Shoulder',
        category: 'Blouse',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'frontLength',
        label: 'Front Length',
        category: 'Blouse',
        isRequired: true,
      ),
    ];
  }

  static List<MeasurementField> getMaxiFields() {
    return [
      const MeasurementField(
        key: 'fullHeight',
        label: 'Full Height',
        category: 'Maxi',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'topLength',
        label: 'Top Length',
        category: 'Maxi',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'chest',
        label: 'Chest',
        category: 'Maxi',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'hip',
        label: 'Hip',
        category: 'Maxi',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'waist',
        label: 'Waist',
        category: 'Maxi',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'sleeveLength',
        label: 'Sleeve Length',
        category: 'Maxi',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'armHole',
        label: 'Arm Hole',
        category: 'Maxi',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'bottomRound',
        label: 'Bottom Round',
        category: 'Maxi',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'capHeight',
        label: 'Cap Height',
        category: 'Maxi',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'frontNeck',
        label: 'Front Neck',
        category: 'Maxi',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'backNeck',
        label: 'Back Neck',
        category: 'Maxi',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'neckWidth',
        label: 'Neck Width',
        category: 'Maxi',
        isRequired: true,
      ),
      const MeasurementField(
        key: 'shoulder',
        label: 'Shoulder',
        category: 'Maxi',
        isRequired: true,
      ),
    ];
  }

  static List<MeasurementField> getAllFields() {
    return [
      ..._prefixFields('chudi', getChudiFields()),
      ..._prefixFields('blouse', getBlouseFields()),
      ..._prefixFields('maxi', getMaxiFields()),
    ];
  }

  static List<MeasurementField> _prefixFields(
    String prefix,
    List<MeasurementField> fields,
  ) {
    return fields
        .map((field) => field.copyWith(key: '${prefix}_${field.key}'))
        .toList();
  }

  static List<MeasurementField> getFieldsForType(MeasurementType type) {
    switch (type) {
      case MeasurementType.chudi:
        return getChudiFields();
      case MeasurementType.blouse:
        return getBlouseFields();
      case MeasurementType.maxi:
        return getMaxiFields();
      case MeasurementType.all:
        return getAllFields();
    }
  }
}

