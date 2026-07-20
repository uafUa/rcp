import 'package:flutter/material.dart';
import '../models/measurement_unit.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';

/// A reusable dropdown for selecting a measurement unit, grouped by category.
class UnitSelector extends StatelessWidget {
  final int? selectedUnitId;
  final List<MeasurementUnit> units;
  final ValueChanged<MeasurementUnit?> onUnitSelected;
  final bool allowCustom;

  const UnitSelector({
    super.key,
    this.selectedUnitId,
    required this.units,
    required this.onUnitSelected,
    this.allowCustom = false,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: selectedUnitId,
      decoration: InputDecoration(
        labelText: 'Unit',
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.lightBlueGray, width: 2),
        ),
      ),
      items: _buildDropdownItems(),
      onChanged: (value) {
        if (value == null) {
          onUnitSelected(null);
          return;
        }
        final unit = units.where((u) => u.id == value).firstOrNull;
        onUnitSelected(unit);
      },
    );
  }

  List<DropdownMenuItem<int>> _buildDropdownItems() {
    // Group units by category
    final grouped = <String, List<MeasurementUnit>>{};
    for (final unit in units) {
      grouped.putIfAbsent(unit.category, () => []).add(unit);
    }

    final items = <DropdownMenuItem<int>>[];

    for (final entry in grouped.entries) {
      // Category header (disabled)
      items.add(DropdownMenuItem<int>(
        enabled: false,
        value: null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          color: AppColors.paleBackground,
          child: Text(
            entry.key.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.mediumGray,
            ),
          ),
        ),
      ));

      // Units in this category
      for (final unit in entry.value) {
        items.add(DropdownMenuItem<int>(
          value: unit.id,
          child: Row(
            children: [
              Expanded(
                child: Text('${unit.name} (${unit.abbreviation})'),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.paleSky,
                  borderRadius: AppRadius.smallRadius,
                ),
                child: Text(
                  unit.system,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.skyBlue,
                  ),
                ),
              ),
            ],
          ),
        ));
      }
    }

    return items;
  }
}
