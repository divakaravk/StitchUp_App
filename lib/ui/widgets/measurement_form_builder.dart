import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/config/measurement_config.dart';
import '../../domain/models/measurement_field.dart';
import '../../domain/models/measurement.dart';

class MeasurementFormBuilder extends StatefulWidget {
  final MeasurementType measurementType;
  final Map<String, double?>? initialValues;
  final Function(Map<String, double?>) onChanged;

  const MeasurementFormBuilder({
    super.key,
    required this.measurementType,
    this.initialValues,
    required this.onChanged,
  });

  @override
  State<MeasurementFormBuilder> createState() => _MeasurementFormBuilderState();
}

class _MeasurementFormBuilderState extends State<MeasurementFormBuilder> {
  late Map<String, double?> _values;
  late List<MeasurementField> _fields;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focusNodes = {};

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    _fields = MeasurementConfig.getFieldsForType(widget.measurementType);
    _values = Map<String, double?>.from(widget.initialValues ?? {});
    // Initialize empty values for all fields
    for (var field in _fields) {
      _values.putIfAbsent(field.key, () => null);
      // Initialize controllers with formatted values
      _controllers.putIfAbsent(
        field.key,
        () => TextEditingController(
          text: _formatNumber(_values[field.key]),
        ),
      );
      // Initialize focus nodes
      _focusNodes.putIfAbsent(
        field.key,
        () => FocusNode(),
      );
    }
  }

  @override
  void didUpdateWidget(MeasurementFormBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Check if initialValues changed (e.g., when loading existing measurement)
    final initialValuesChanged = oldWidget.initialValues != widget.initialValues;
    if (initialValuesChanged && widget.initialValues != null) {
      // Update values from initialValues
      for (var entry in widget.initialValues!.entries) {
        _values[entry.key] = entry.value;
        // Update or create controller text
        final controller = _controllers.putIfAbsent(
          entry.key,
          () => TextEditingController(),
        );
        final formatted = _formatNumber(entry.value);
        if (controller.text != formatted) {
          controller.text = formatted;
          // Move cursor to end
          controller.selection = TextSelection.collapsed(
            offset: formatted.length,
          );
        }
      }
      // Also update values for fields that might not be in initialValues
      for (var field in _fields) {
        if (widget.initialValues!.containsKey(field.key)) {
          _values[field.key] = widget.initialValues![field.key];
        } else if (!_values.containsKey(field.key)) {
          _values[field.key] = null;
        }
      }
    }
    
    // Update fields when measurement type changes
    if (oldWidget.measurementType != widget.measurementType) {
      // Dispose old controllers and focus nodes
      for (var controller in _controllers.values) {
        controller.dispose();
      }
      _controllers.clear();
      for (var focusNode in _focusNodes.values) {
        focusNode.dispose();
      }
      _focusNodes.clear();
      
      // Update fields
      _fields = MeasurementConfig.getFieldsForType(widget.measurementType);
      // Keep only values that are relevant to the new type
      final newValues = <String, double?>{};
      final newFieldKeys = _fields.map((f) => f.key).toSet();
      
      // Preserve values from initialValues if available
      if (widget.initialValues != null) {
        for (var entry in widget.initialValues!.entries) {
          if (newFieldKeys.contains(entry.key)) {
            newValues[entry.key] = entry.value;
          }
        }
      } else {
        // Otherwise keep existing values
        for (var key in _values.keys) {
          if (newFieldKeys.contains(key)) {
            newValues[key] = _values[key];
          }
        }
      }
      
      // Initialize empty values for new fields
      for (var field in _fields) {
        newValues.putIfAbsent(field.key, () => null);
        // Create new controllers with formatted text
        _controllers.putIfAbsent(
          field.key,
          () => TextEditingController(
            text: _formatNumber(newValues[field.key]),
          ),
        );
        // Create new focus nodes
        _focusNodes.putIfAbsent(
          field.key,
          () => FocusNode(),
        );
      }
      _values = newValues;
      // Notify parent of the change
      widget.onChanged(_values);
    }
  }

  @override
  void dispose() {
    // Dispose all controllers
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    // Dispose all focus nodes
    for (var focusNode in _focusNodes.values) {
      focusNode.dispose();
    }
    _focusNodes.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final groupedFields = <String, List<MeasurementField>>{};
    for (var field in _fields) {
      groupedFields.putIfAbsent(field.category, () => []).add(field);
    }

    if (_fields.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.straighten_outlined,
                size: 64,
                color: colorScheme.onSurfaceVariant.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'Select a measurement type',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: groupedFields.entries.map((entry) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: colorScheme.outlineVariant,
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getCategoryIcon(entry.key),
                      size: 18,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    entry.key,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...entry.value.map((field) {
                // Get the flat index of this field in all fields
                final flatIndex = _fields.indexOf(field);
                final isLastField = flatIndex == _fields.length - 1;
                return _buildField(
                  field,
                  theme,
                  colorScheme,
                  isLast: isLastField,
                );
              }),
            ],
          ),
        );
      }).toList(),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'top':
        return Icons.checkroom_rounded;
      case 'pant':
        return Icons.airline_seat_flat_rounded;
      case 'blouse':
        return Icons.woman_rounded;
      case 'maxi':
        return Icons.airline_seat_flat_rounded;
      default:
        return Icons.straighten_rounded;
    }
  }

  // Helper to format number: show "2" instead of "2.0", but "2.75" as "2.75"
  String _formatNumber(double? value) {
    if (value == null) return '';
    // Check if it's a whole number
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    // For decimals, remove trailing zeros
    return value.toString().replaceAll(RegExp(r'\.?0+$'), '');
  }

  Widget _buildField(
    MeasurementField field,
    ThemeData theme,
    ColorScheme colorScheme, {
    required bool isLast,
  }) {
    final controller = _controllers[field.key];
    final focusNode = _focusNodes[field.key];
    if (controller == null || focusNode == null) {
      return const SizedBox.shrink();
    }
    
    // Get the next field's focus node
    final currentIndex = _fields.indexOf(field);
    FocusNode? nextFocusNode;
    if (!isLast && currentIndex < _fields.length - 1) {
      final nextField = _fields[currentIndex + 1];
      nextFocusNode = _focusNodes[nextField.key];
    }
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: ValueKey('${field.key}_${widget.measurementType}'),
        controller: controller,
        focusNode: focusNode,
        textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
        decoration: InputDecoration(
          labelText: field.label,
          hintText: 'Enter ${field.label.toLowerCase()}',
          suffixText: 'cm',
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: colorScheme.outlineVariant,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: colorScheme.outlineVariant,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: colorScheme.primary,
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: colorScheme.error,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: colorScheme.error,
              width: 2,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          // Allow decimal numbers like 0.75, 2.75, etc.
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
        onChanged: (value) {
          // Allow empty values (clearing) - set to null immediately
          if (value.isEmpty || value.trim().isEmpty) {
            _values[field.key] = null;
            widget.onChanged(_values);
            return;
          }
          // Allow decimal values like 0.75, 2.75, etc.
          final doubleValue = double.tryParse(value);
          if (doubleValue != null && doubleValue >= 0) {
            _values[field.key] = doubleValue;
            widget.onChanged(_values);
          }
          // If invalid, don't update the value but allow typing to continue
        },
        onEditingComplete: () {
          // Format the number when user finishes editing (e.g., "2" stays "2", not "2.0")
          final value = _values[field.key];
          if (value != null) {
            final formatted = _formatNumber(value);
            if (controller.text != formatted) {
              controller.text = formatted;
              controller.selection = TextSelection.collapsed(
                offset: formatted.length,
              );
            }
          }
          // Move to next field if not last
          if (!isLast && nextFocusNode != null) {
            nextFocusNode.requestFocus();
          }
        },
        onFieldSubmitted: (value) {
          // Format the number
          final numValue = _values[field.key];
          if (numValue != null) {
            final formatted = _formatNumber(numValue);
            if (controller.text != formatted) {
              controller.text = formatted;
              controller.selection = TextSelection.collapsed(
                offset: formatted.length,
              );
            }
          }
          // Move to next field if not last
          if (!isLast && nextFocusNode != null) {
            nextFocusNode.requestFocus();
          }
        },
        validator: field.isRequired
            ? (value) {
                // Only validate on form submission, allow clearing during typing
                if (value == null || value.trim().isEmpty) {
                  return 'Required';
                }
                final doubleValue = double.tryParse(value);
                if (doubleValue == null) {
                  return 'Invalid number';
                }
                if (doubleValue < 0) {
                  return 'Must be positive';
                }
                return null;
              }
            : (value) {
                // For optional fields, validate format if value is provided
                if (value != null && value.trim().isNotEmpty) {
                  final doubleValue = double.tryParse(value);
                  if (doubleValue == null) {
                    return 'Invalid number';
                  }
                  if (doubleValue < 0) {
                    return 'Must be positive';
                  }
                }
                return null;
              },
      ),
    );
  }
}

