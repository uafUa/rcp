import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/baking_form.dart';
import '../providers/ingredient_provider.dart';
import '../widgets/search_field.dart';
import '../widgets/app_card.dart';
import '../widgets/app_tag.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';
import '../utils/responsive.dart';

class FormLibraryPage extends StatefulWidget {
  const FormLibraryPage({super.key});

  @override
  State<FormLibraryPage> createState() => _FormLibraryPageState();
}

class _FormLibraryPageState extends State<FormLibraryPage> {
  String _searchQuery = '';
  String? _selectedShape;

  final List<String> _shapes = [
    'All',
    'Round',
    'Square',
    'Rectangular',
    'Loaf',
    'Bundt',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    // Load baking forms on page init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<IngredientProvider>().loadBakingForms();
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  void _onShapeChanged(String? shape) {
    setState(() {
      _selectedShape = shape == 'All' ? null : shape;
    });
  }

  List<BakingForm> _getFilteredForms(List<BakingForm> forms) {
    return forms.where((form) {
      final matchesSearch = _searchQuery.isEmpty ||
          form.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (form.shape?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
              false);

      final matchesShape =
          _selectedShape == null || form.shape?.toLowerCase() == _selectedShape?.toLowerCase();

      return matchesSearch && matchesShape;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final isDesktop = ResponsiveHelper.isDesktop(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, isMobile),
            _buildFilters(context, isMobile),
            Expanded(
              child: _buildFormList(context, isMobile, isDesktop),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isMobile) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(isMobile ? AppSpacing.base : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bento, color: AppColors.warmTan, size: 32),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Baking Forms',
                style: isMobile
                    ? AppTypography.h2Mobile(context)
                    : AppTypography.h1Desktop(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.base),
          SearchField(
            hintText: 'Search baking forms...',
            onChanged: _onSearchChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(BuildContext context, bool isMobile) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppSpacing.base : AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _shapes
              .map((shape) => Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: AppTag(
                      label: shape,
                      color: _selectedShape == shape ||
                              (shape == 'All' && _selectedShape == null)
                          ? AppColors.warmTan
                          : AppColors.lightGray,
                      onTap: () => _onShapeChanged(shape),
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildFormList(BuildContext context, bool isMobile, bool isDesktop) {
    return Consumer<IngredientProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.warmTan),
          );
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: AppColors.errorRed,
                ),
                const SizedBox(height: AppSpacing.base),
                Text(
                  'Error loading baking forms',
                  style: AppTypography.bodyLarge(context),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  provider.error!,
                  style: AppTypography.bodySmall(context)
                      .copyWith(color: AppColors.mediumGray),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                ElevatedButton(
                  onPressed: () => provider.loadBakingForms(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final forms = _getFilteredForms(provider.bakingForms);

        if (forms.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.search_off,
                  size: 64,
                  color: AppColors.mediumGray,
                ),
                const SizedBox(height: AppSpacing.base),
                Text(
                  'No baking forms found',
                  style: AppTypography.bodyLarge(context),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Try adjusting your search or filters',
                  style: AppTypography.bodySmall(context)
                      .copyWith(color: AppColors.mediumGray),
                ),
              ],
            ),
          );
        }

        // Desktop: 3-column grid
        if (isDesktop) {
          return GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.xl),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: AppSpacing.lg,
              mainAxisSpacing: AppSpacing.lg,
              childAspectRatio: 1.2,
            ),
            itemCount: forms.length,
            itemBuilder: (context, index) {
              return _buildFormCard(context, forms[index], isMobile);
            },
          );
        }

        // Mobile/Tablet: List
        return ListView.separated(
          padding: EdgeInsets.all(isMobile ? AppSpacing.base : AppSpacing.lg),
          itemCount: forms.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.base),
          itemBuilder: (context, index) {
            return _buildFormCard(context, forms[index], isMobile);
          },
        );
      },
    );
  }

  Widget _buildFormCard(
      BuildContext context, BakingForm form, bool isMobile) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.warmTan.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                child: const Icon(
                  Icons.bento,
                  color: AppColors.warmTan,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      form.name,
                      style: isMobile
                          ? AppTypography.h4Mobile(context)
                          : AppTypography.h3Desktop(context),
                    ),
                    if (form.shape != null)
                      AppTag(
                        label: form.shape!,
                        color: AppColors.warmTan,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.base),
          const Divider(color: AppColors.borderGray),
          const SizedBox(height: AppSpacing.sm),

          // Dimensions
          _buildInfoRow(
            context,
            Icons.straighten,
            'Dimensions',
            form.dimensions,
          ),
          const SizedBox(height: AppSpacing.sm),

          // Volume
          _buildInfoRow(
            context,
            Icons.water_drop,
            'Volume',
            '${form.volumeMl.toStringAsFixed(0)} ml',
          ),
          if (form.volumeMl >= 1000) ...[
            const SizedBox(height: AppSpacing.xs),
            Padding(
              padding: const EdgeInsets.only(left: 28),
              child: Text(
                '(${(form.volumeMl / 1000).toStringAsFixed(2)} liters)',
                style: AppTypography.bodySmall(context)
                    .copyWith(color: AppColors.mediumGray),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      BuildContext context, IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: AppColors.mediumGray,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.bodySmall(context).copyWith(
                  color: AppColors.mediumGray,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: AppTypography.bodyMedium(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
