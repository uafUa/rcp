import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/measurement_unit.dart';
import '../providers/ingredient_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';
import '../utils/responsive.dart';
import '../widgets/app_button.dart';
import '../widgets/app_tag.dart';

class MeasurementUnitsPage extends StatefulWidget {
  const MeasurementUnitsPage({super.key});

  @override
  State<MeasurementUnitsPage> createState() => _MeasurementUnitsPageState();
}

class _MeasurementUnitsPageState extends State<MeasurementUnitsPage> {
  String _searchQuery = '';
  String? _categoryFilter;
  String? _systemFilter;

  List<MeasurementUnit> _filteredUnits(List<MeasurementUnit> units) {
    return units.where((u) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!u.name.toLowerCase().contains(q) &&
            !u.abbreviation.toLowerCase().contains(q)) {
          return false;
        }
      }
      if (_categoryFilter != null && _categoryFilter != 'All') {
        if (u.category != _categoryFilter) return false;
      }
      if (_systemFilter != null && _systemFilter != 'All') {
        if (u.system != _systemFilter) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return Scaffold(
      backgroundColor: AppColors.paleBackground,
      body: Consumer<IngredientProvider>(
        builder: (context, provider, child) {
          final units = _filteredUnits(provider.measurementUnits);

          return Column(
            children: [
              _buildHeader(context, isMobile),
              Expanded(
                child: isMobile
                    ? _buildMobileList(units)
                    : _buildDesktopTable(units),
              ),
            ],
          );
        },
      ),
      floatingActionButton: isMobile
          ? FloatingActionButton(
              backgroundColor: AppColors.skyBlue,
              onPressed: () => _showAddUnitDialog(context),
              child: const Icon(Icons.add, color: AppColors.white),
            )
          : null,
    );
  }

  Widget _buildHeader(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? AppSpacing.base : AppSpacing.lg),
      color: AppColors.white,
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Measurement Units',
                  style: AppTypography.h2Mobile(context),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search units...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(child: _buildCategoryDropdown()),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: _buildSystemDropdown()),
                  ],
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Measurement Units',
                  style: AppTypography.h1Desktop(context),
                ),
                const SizedBox(height: AppSpacing.base),
                Row(
                  children: [
                    SizedBox(
                      width: 320,
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search units...',
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (v) => setState(() => _searchQuery = v),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.base),
                    SizedBox(width: 180, child: _buildCategoryDropdown()),
                    const SizedBox(width: AppSpacing.base),
                    SizedBox(width: 160, child: _buildSystemDropdown()),
                    const Spacer(),
                    AppButton(
                      label: 'Add Unit',
                      icon: Icons.add,
                      variant: AppButtonVariant.primary,
                      onPressed: () => _showAddUnitDialog(context),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _categoryFilter,
      decoration: const InputDecoration(
        labelText: 'Category',
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: ['All', 'Weight', 'Volume', 'Count', 'Length', 'Temperature']
          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
          .toList(),
      onChanged: (v) => setState(() => _categoryFilter = v),
    );
  }

  Widget _buildSystemDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _systemFilter,
      decoration: const InputDecoration(
        labelText: 'System',
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: ['All', 'Metric', 'Imperial', 'Universal']
          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
          .toList(),
      onChanged: (v) => setState(() => _systemFilter = v),
    );
  }

  Widget _buildDesktopTable(List<MeasurementUnit> units) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: AppRadius.largeRadius,
          border: Border.all(color: AppColors.lightBlueGray, width: 2),
        ),
        child: Column(
          children: [
            // Table header
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.base,
              ),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.lightBlueGray, width: 2),
                ),
              ),
              child: Row(
                children: [
                  _tableHeader('Name', flex: 3),
                  _tableHeader('Abbreviation', flex: 2),
                  _tableHeader('Category', flex: 2),
                  _tableHeader('System', flex: 2),
                  _tableHeader('Base Factor', flex: 2),
                  _tableHeader('Actions', flex: 2),
                ],
              ),
            ),
            // Table rows
            ...units.map((unit) => _buildTableRow(unit)),
            if (units.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  'No units match your filters',
                  style: AppTypography.bodyMedium(context)
                      .copyWith(color: AppColors.mediumGray),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tableHeader(String label, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.mediumGray,
        ),
      ),
    );
  }

  Widget _buildTableRow(MeasurementUnit unit) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        hoverColor: AppColors.paleBackground,
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.lightBlueGray, width: 1),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  unit.name,
                  style: AppTypography.bodyMedium(context)
                      .copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  unit.abbreviation,
                  style: AppTypography.bodyMedium(context)
                      .copyWith(color: AppColors.mediumGray),
                ),
              ),
              Expanded(
                flex: 2,
                child: AppTag(label: unit.category, color: AppColors.skyBlue),
              ),
              Expanded(
                flex: 2,
                child: AppTag(
                  label: unit.system,
                  color: unit.system == 'Metric'
                      ? AppColors.sageGreen
                      : AppColors.skyBlue,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  unit.toBaseFactor.toString(),
                  style: AppTypography.bodySmall(context)
                      .copyWith(color: AppColors.mediumGray),
                ),
              ),
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    SizedBox(
                      width: 32,
                      height: 32,
                      child: IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        color: AppColors.mediumGray,
                        padding: EdgeInsets.zero,
                        onPressed: () {},
                        tooltip: 'Edit',
                      ),
                    ),
                    const SizedBox(width: 4),
                    SizedBox(
                      width: 32,
                      height: 32,
                      child: IconButton(
                        icon: const Icon(Icons.delete_outlined, size: 16),
                        color: AppColors.mediumGray,
                        padding: EdgeInsets.zero,
                        onPressed: () {},
                        tooltip: 'Delete',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileList(List<MeasurementUnit> units) {
    if (units.isEmpty) {
      return Center(
        child: Text(
          'No units match your filters',
          style: AppTypography.bodyMedium(context)
              .copyWith(color: AppColors.mediumGray),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.base),
      itemCount: units.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final unit = units[index];
        return Container(
          padding: const EdgeInsets.all(AppSpacing.base),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: AppRadius.mediumRadius,
            border: Border.all(color: AppColors.lightBlueGray, width: 2),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${unit.name} (${unit.abbreviation})',
                      style: AppTypography.bodyMedium(context)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        AppTag(
                            label: unit.category, color: AppColors.skyBlue),
                        const SizedBox(width: AppSpacing.sm),
                        AppTag(
                          label: unit.system,
                          color: unit.system == 'Metric'
                              ? AppColors.sageGreen
                              : AppColors.skyBlue,
                        ),
                      ],
                    ),
                    if (unit.description != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        unit.description!,
                        style: AppTypography.bodySmall(context)
                            .copyWith(color: AppColors.mediumGray),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_vert, color: AppColors.mediumGray),
                onPressed: () {},
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddUnitDialog(BuildContext context) {
    // TODO: Implement add unit dialog/bottom sheet
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add unit - coming soon')),
    );
  }
}
