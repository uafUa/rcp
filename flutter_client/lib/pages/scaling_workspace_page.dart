import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/recipe.dart';
import '../models/baking_form.dart';
import '../providers/ingredient_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';
import '../utils/responsive.dart';

class ScalingWorkspacePage extends StatefulWidget {
  final Recipe? initialRecipe;

  const ScalingWorkspacePage({
    super.key,
    this.initialRecipe,
  });

  @override
  State<ScalingWorkspacePage> createState() => _ScalingWorkspacePageState();
}

class _ScalingWorkspacePageState extends State<ScalingWorkspacePage> {
  Recipe? _selectedRecipe;
  BakingForm? _originalForm;
  BakingForm? _targetForm;
  Map<String, double>? _scaledIngredients;
  double? _scalingFactor;
  int? _adjustedBakeTime;
  int? _adjustedBakeTemp;

  @override
  void initState() {
    super.initState();
    _selectedRecipe = widget.initialRecipe;

    // Load baking forms
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<IngredientProvider>().loadBakingForms();
    });
  }

  void _calculateScaling() {
    if (_originalForm == null || _targetForm == null || _selectedRecipe == null) {
      return;
    }

    // Calculate scaling factor based on volume
    final factor = _targetForm!.volumeMl / _originalForm!.volumeMl;

    // Scale ingredients
    final scaled = <String, double>{};
    for (final ingredient in _selectedRecipe!.ingredients) {
      scaled[ingredient.name] = ingredient.quantity * factor;
    }

    // Adjust baking time (smaller forms bake faster)
    final baseTime = _selectedRecipe!.bakeTime;
    int adjustedTime = baseTime;
    if (factor < 1.0) {
      // Smaller form: reduce time by up to 25%
      adjustedTime = (baseTime * (0.75 + 0.25 * factor)).round();
    } else if (factor > 1.0) {
      // Larger form: increase time by up to 50%
      adjustedTime = (baseTime * (1.0 + 0.5 * (factor - 1.0))).round();
    }

    setState(() {
      _scalingFactor = factor;
      _scaledIngredients = scaled;
      _adjustedBakeTime = adjustedTime;
      _adjustedBakeTemp = _selectedRecipe!.bakeTemp; // Temp usually stays the same
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final isDesktop = ResponsiveHelper.isDesktop(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      appBar: AppBar(
        title: const Text('Scale Recipe'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.darkCharcoal,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: SafeArea(
        child: isDesktop
            ? _buildDesktopLayout(context, isMobile)
            : _buildMobileLayout(context, isMobile),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, bool isMobile) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? AppSpacing.base : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildRecipeSelector(context, isMobile),
          const SizedBox(height: AppSpacing.base),
          _buildFormSelector(context, isMobile, true),
          const SizedBox(height: AppSpacing.base),
          _buildFormSelector(context, isMobile, false),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Calculate Scaling',
            variant: AppButtonVariant.primary,
            icon: Icons.calculate,
            onPressed: _originalForm != null && _targetForm != null && _selectedRecipe != null
                ? _calculateScaling
                : null,
          ),
          if (_scaledIngredients != null) ...[
            const SizedBox(height: AppSpacing.lg),
            _buildResults(context, isMobile),
          ],
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, bool isMobile) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left side: Inputs
        Expanded(
          flex: 1,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildRecipeSelector(context, false),
                const SizedBox(height: AppSpacing.base),
                _buildFormSelector(context, false, true),
                const SizedBox(height: AppSpacing.base),
                _buildFormSelector(context, false, false),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Calculate Scaling',
                  variant: AppButtonVariant.primary,
                  icon: Icons.calculate,
                  onPressed: _originalForm != null && _targetForm != null && _selectedRecipe != null
                      ? _calculateScaling
                      : null,
                ),
              ],
            ),
          ),
        ),
        // Right side: Results
        if (_scaledIngredients != null)
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: SingleChildScrollView(
                child: _buildResults(context, false),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRecipeSelector(BuildContext context, bool isMobile) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Recipe',
            style: isMobile
                ? AppTypography.h3Mobile(context)
                : AppTypography.h2Desktop(context),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_selectedRecipe != null)
            Container(
              padding: const EdgeInsets.all(AppSpacing.base),
              decoration: BoxDecoration(
                color: AppColors.skyBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.small),
                border: Border.all(color: AppColors.skyBlue),
              ),
              child: Row(
                children: [
                  const Icon(Icons.restaurant_menu, color: AppColors.skyBlue),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _selectedRecipe!.title,
                      style: AppTypography.bodyMedium(context)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              'No recipe selected. Navigate from a recipe detail page.',
              style: AppTypography.bodySmall(context)
                  .copyWith(color: AppColors.mediumGray),
            ),
        ],
      ),
    );
  }

  Widget _buildFormSelector(BuildContext context, bool isMobile, bool isOriginal) {
    return Consumer<IngredientProvider>(
      builder: (context, provider, child) {
        final forms = provider.bakingForms;
        final selectedForm = isOriginal ? _originalForm : _targetForm;

        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isOriginal ? 'Original Form' : 'Target Form',
                style: isMobile
                    ? AppTypography.h3Mobile(context)
                    : AppTypography.h2Desktop(context),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (provider.isLoading)
                const Center(
                  child: CircularProgressIndicator(color: AppColors.skyBlue),
                )
              else if (forms.isEmpty)
                Text(
                  'No baking forms available',
                  style: AppTypography.bodySmall(context)
                      .copyWith(color: AppColors.mediumGray),
                )
              else
                DropdownButtonFormField<BakingForm>(
                  initialValue: selectedForm,
                  decoration: InputDecoration(
                    hintText: 'Select a baking form',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.small),
                      borderSide: const BorderSide(color: AppColors.borderGray),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.small),
                      borderSide: const BorderSide(color: AppColors.borderGray),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.small),
                      borderSide: const BorderSide(color: AppColors.skyBlue, width: 2),
                    ),
                  ),
                  items: forms.map((form) {
                    return DropdownMenuItem<BakingForm>(
                      value: form,
                      child: Text(
                        '${form.name} (${form.volumeMl}ml)',
                        style: AppTypography.bodyMedium(context),
                      ),
                    );
                  }).toList(),
                  onChanged: (BakingForm? value) {
                    setState(() {
                      if (isOriginal) {
                        _originalForm = value;
                      } else {
                        _targetForm = value;
                      }
                      // Reset results when forms change
                      _scaledIngredients = null;
                      _scalingFactor = null;
                    });
                  },
                ),
              if (selectedForm != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${selectedForm.dimensions} • ${selectedForm.volumeMl}ml',
                  style: AppTypography.bodySmall(context)
                      .copyWith(color: AppColors.mediumGray),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildResults(BuildContext context, bool isMobile) {
    if (_scaledIngredients == null || _selectedRecipe == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Scaled Recipe',
          style: isMobile
              ? AppTypography.h3Mobile(context)
              : AppTypography.h2Desktop(context),
        ),
        const SizedBox(height: AppSpacing.base),

        // Scaling factor
        AppCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Scaling Factor:',
                style: AppTypography.bodyLarge(context)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                '${_scalingFactor!.toStringAsFixed(2)}x',
                style: AppTypography.bodyLarge(context).copyWith(
                  color: AppColors.skyBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.base),

        // Baking adjustments
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Baking Adjustments',
                style: AppTypography.bodyLarge(context)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildAdjustmentRow(
                context,
                'Temperature:',
                '$_adjustedBakeTemp°C',
                _adjustedBakeTemp == _selectedRecipe!.bakeTemp,
              ),
              const SizedBox(height: AppSpacing.xs),
              _buildAdjustmentRow(
                context,
                'Time:',
                '$_adjustedBakeTime min',
                _adjustedBakeTime == _selectedRecipe!.bakeTime,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.base),

        // Scaled ingredients
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Scaled Ingredients',
                style: AppTypography.bodyLarge(context)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.sm),
              ..._selectedRecipe!.ingredients.map((ingredient) {
                final scaledQty = _scaledIngredients![ingredient.name]!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(top: 8, right: AppSpacing.sm),
                        decoration: const BoxDecoration(
                          color: AppColors.sageGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: AppTypography.bodyMedium(context),
                            children: [
                              TextSpan(
                                text: '${scaledQty.toStringAsFixed(1)} ${ingredient.unit}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkCharcoal,
                                ),
                              ),
                              TextSpan(
                                text: ' ${ingredient.name}',
                                style: const TextStyle(color: AppColors.darkCharcoal),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAdjustmentRow(
      BuildContext context, String label, String value, bool unchanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.bodyMedium(context)),
        Row(
          children: [
            Text(
              value,
              style: AppTypography.bodyMedium(context).copyWith(
                fontWeight: FontWeight.w600,
                color: unchanged ? AppColors.mediumGray : AppColors.sageGreen,
              ),
            ),
            if (unchanged) ...[
              const SizedBox(width: AppSpacing.xs),
              const Icon(
                Icons.check_circle,
                size: 16,
                color: AppColors.mediumGray,
              ),
            ],
          ],
        ),
      ],
    );
  }
}
