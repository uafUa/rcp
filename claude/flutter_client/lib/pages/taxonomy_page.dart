import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/taxonomy_node.dart';
import '../providers/taxonomy_provider.dart';
import '../widgets/app_card.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';
import '../utils/responsive.dart';

class TaxonomyPage extends StatefulWidget {
  const TaxonomyPage({super.key});

  @override
  State<TaxonomyPage> createState() => _TaxonomyPageState();
}

class _TaxonomyPageState extends State<TaxonomyPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<TaxonomyProvider>();
      if (provider.categoryTree.isEmpty &&
          provider.tagTree.isEmpty &&
          provider.ingredientTree.isEmpty) {
        provider.loadAll();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, isMobile),
            _buildTabs(context),
            Expanded(
              child: _buildContent(context, isMobile),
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
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Taxonomies',
              style: isMobile
                  ? AppTypography.h2Mobile(context)
                  : AppTypography.h1Desktop(context),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.skyBlue),
            onPressed: () => context.read<TaxonomyProvider>().loadAll(),
            tooltip: 'Refresh',
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(BuildContext context) {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.skyBlue,
        unselectedLabelColor: AppColors.mediumGray,
        indicatorColor: AppColors.skyBlue,
        indicatorWeight: 3,
        tabs: const [
          Tab(text: 'Categories', icon: Icon(Icons.folder_outlined, size: 20)),
          Tab(
              text: 'Ingredients',
              icon: Icon(Icons.kitchen_outlined, size: 20)),
          Tab(text: 'Tags', icon: Icon(Icons.label_outlined, size: 20)),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isMobile) {
    return Consumer<TaxonomyProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.skyBlue),
          );
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline,
                    size: 48, color: AppColors.errorRed),
                const SizedBox(height: AppSpacing.base),
                Text('Error loading taxonomies',
                    style: AppTypography.bodyLarge(context)),
                const SizedBox(height: AppSpacing.sm),
                Text(provider.error!,
                    style: AppTypography.bodySmall(context)
                        .copyWith(color: AppColors.mediumGray),
                    textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.lg),
                ElevatedButton(
                  onPressed: () => provider.loadAll(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        return TabBarView(
          controller: _tabController,
          children: [
            _TaxonomyTreeView(
              nodes: provider.categoryTree,
              taxonomyType: TaxonomyType.category,
              isMobile: isMobile,
            ),
            _TaxonomyTreeView(
              nodes: provider.ingredientTree,
              taxonomyType: TaxonomyType.ingredient,
              isMobile: isMobile,
            ),
            _TaxonomyTreeView(
              nodes: provider.tagTree,
              taxonomyType: TaxonomyType.tag,
              isMobile: isMobile,
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Tree View
// ---------------------------------------------------------------------------

class _TaxonomyTreeView extends StatelessWidget {
  final List<TaxonomyNode> nodes;
  final TaxonomyType taxonomyType;
  final bool isMobile;

  const _TaxonomyTreeView({
    required this.nodes,
    required this.taxonomyType,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    if (nodes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              taxonomyType == TaxonomyType.category
                  ? Icons.folder_open
                  : taxonomyType == TaxonomyType.ingredient
                      ? Icons.kitchen_outlined
                      : Icons.label_off,
              size: 64,
              color: AppColors.mediumGray,
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              'No ${taxonomyType.label.toLowerCase()}s yet',
              style: AppTypography.bodyLarge(context),
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: () => _showCreateDialog(context, null),
              icon: const Icon(Icons.add),
              label: Text('Add ${taxonomyType.label}'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.all(isMobile ? AppSpacing.base : AppSpacing.lg),
            children: [
              for (final node in nodes)
                _TaxonomyNodeTile(
                  node: node,
                  depth: 0,
                  taxonomyType: taxonomyType,
                  isMobile: isMobile,
                ),
            ],
          ),
        ),
        _buildAddButton(context),
      ],
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(AppSpacing.base),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _showCreateDialog(context, null),
          icon: const Icon(Icons.add, size: 20),
          label: Text('Add ${taxonomyType.label}'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.skyBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
          ),
        ),
      ),
    );
  }

  void _showCreateDialog(BuildContext context, int? parentId) {
    _showTaxonomyDialog(context, taxonomyType, parentId: parentId);
  }
}

// ---------------------------------------------------------------------------
// Single Node Tile (recursive)
// ---------------------------------------------------------------------------

class _TaxonomyNodeTile extends StatefulWidget {
  final TaxonomyNode node;
  final int depth;
  final TaxonomyType taxonomyType;
  final bool isMobile;

  const _TaxonomyNodeTile({
    required this.node,
    required this.depth,
    required this.taxonomyType,
    required this.isMobile,
  });

  @override
  State<_TaxonomyNodeTile> createState() => _TaxonomyNodeTileState();
}

class _TaxonomyNodeTileState extends State<_TaxonomyNodeTile> {
  bool _expanded = true;
  bool _isEditingName = false;
  bool _isSavingName = false;
  late final TextEditingController _nameController;
  late final FocusNode _nameFocusNode;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.node.name);
    _nameFocusNode = FocusNode();
    _nameFocusNode.addListener(_handleNameFocusChange);
  }

  @override
  void didUpdateWidget(covariant _TaxonomyNodeTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEditingName && oldWidget.node.name != widget.node.name) {
      _nameController.text = widget.node.name;
    }
  }

  @override
  void dispose() {
    _nameFocusNode.removeListener(_handleNameFocusChange);
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _handleNameFocusChange() {
    // If focus leaves the editor and nothing changed, close edit mode.
    if (_nameFocusNode.hasFocus || !_isEditingName || _isSavingName) return;
    final current = _nameController.text.trim();
    if (current == widget.node.name || current.isEmpty) {
      _cancelInlineEdit();
    }
  }

  void _startInlineEdit() {
    if (_isSavingName) return;
    setState(() {
      _isEditingName = true;
      _nameController.text = widget.node.name;
      _nameController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _nameController.text.length,
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nameFocusNode.requestFocus();
    });
  }

  void _cancelInlineEdit() {
    if (_isSavingName) return;
    setState(() {
      _isEditingName = false;
      _nameController.text = widget.node.name;
    });
  }

  Future<void> _saveInlineEdit() async {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) {
      _nameFocusNode.requestFocus();
      return;
    }

    if (newName == widget.node.name) {
      setState(() => _isEditingName = false);
      return;
    }

    if (widget.node.id == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to rename item without ID')),
      );
      return;
    }

    setState(() => _isSavingName = true);
    final success = await context.read<TaxonomyProvider>().updateNode(
          widget.node.copyWith(name: newName),
        );

    if (!mounted) return;
    setState(() {
      _isSavingName = false;
      if (success) _isEditingName = false;
    });

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to rename taxonomy item')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasChildren = widget.node.children.isNotEmpty;
    final indent = widget.depth * 24.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: indent),
          child: AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                // Expand/collapse toggle
                if (hasChildren)
                  InkWell(
                    onTap: () => setState(() => _expanded = !_expanded),
                    borderRadius: AppRadius.smallRadius,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        _expanded
                            ? Icons.keyboard_arrow_down
                            : Icons.keyboard_arrow_right,
                        size: 20,
                        color: AppColors.mediumGray,
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 28),

                const SizedBox(width: AppSpacing.sm),

                // Icon
                Icon(
                  widget.taxonomyType == TaxonomyType.category
                      ? (hasChildren ? Icons.folder : Icons.folder_outlined)
                      : widget.taxonomyType == TaxonomyType.ingredient
                          ? Icons.kitchen_outlined
                          : Icons.label_outlined,
                  size: 20,
                  color: AppColors.skyBlue,
                ),

                const SizedBox(width: AppSpacing.sm),

                // Name
                Expanded(
                  child: _isEditingName
                      ? TextField(
                          controller: _nameController,
                          focusNode: _nameFocusNode,
                          enabled: !_isSavingName,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _saveInlineEdit(),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(),
                          ),
                        )
                      : Align(
                          alignment: Alignment.centerLeft,
                          child: InkWell(
                            onTap: _startInlineEdit,
                            borderRadius: AppRadius.smallRadius,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                                vertical: 4,
                              ),
                              child: Text(
                                widget.node.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    AppTypography.bodyMedium(context).copyWith(
                                  fontWeight: widget.depth == 0
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                        ),
                ),

                // Recipe count
                if (widget.node.totalRecipeCount != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.paleSky,
                      borderRadius: BorderRadius.circular(AppRadius.small),
                    ),
                    child: Text(
                      '${widget.node.totalRecipeCount}',
                      style: AppTypography.bodySmall(context).copyWith(
                        color: AppColors.skyBlue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                // Actions
                if (_isEditingName)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: _isSavingName ? null : _saveInlineEdit,
                        tooltip: 'Save',
                        icon: _isSavingName
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.skyBlue,
                                ),
                              )
                            : const Icon(
                                Icons.check,
                                size: 20,
                                color: AppColors.sageGreen,
                              ),
                      ),
                      IconButton(
                        onPressed: _isSavingName ? null : _cancelInlineEdit,
                        tooltip: 'Cancel',
                        icon: const Icon(
                          Icons.close,
                          size: 20,
                          color: AppColors.mediumGray,
                        ),
                      ),
                    ],
                  )
                else
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert,
                        size: 20, color: AppColors.mediumGray),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'add_child',
                        child: Row(
                          children: [
                            Icon(Icons.add, size: 18),
                            SizedBox(width: 8),
                            Text('Add Sub-item'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete,
                                size: 18, color: AppColors.errorRed),
                            SizedBox(width: 8),
                            Text('Delete',
                                style: TextStyle(color: AppColors.errorRed)),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      switch (value) {
                        case 'add_child':
                          _showTaxonomyDialog(
                            context,
                            widget.taxonomyType,
                            parentId: widget.node.id,
                          );
                          break;
                        case 'edit':
                          _showTaxonomyDialog(
                            context,
                            widget.taxonomyType,
                            existingNode: widget.node,
                          );
                          break;
                        case 'delete':
                          _showDeleteConfirmation(context, widget.node);
                          break;
                      }
                    },
                  ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 4),

        // Children (recursive)
        if (hasChildren && _expanded)
          for (final child in widget.node.children)
            _TaxonomyNodeTile(
              node: child,
              depth: widget.depth + 1,
              taxonomyType: widget.taxonomyType,
              isMobile: widget.isMobile,
            ),
      ],
    );
  }

  void _showDeleteConfirmation(BuildContext context, TaxonomyNode node) {
    final hasChildren = node.children.isNotEmpty;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${node.name}"?'),
        content: Text(
          hasChildren
              ? 'This item has sub-items. They will be moved to the parent level.'
              : 'This will remove the ${widget.taxonomyType.label.toLowerCase()} permanently.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<TaxonomyProvider>().deleteNode(
                    node.id!,
                    widget.taxonomyType,
                    strategy: DeleteTaxonomyStrategy.reparent,
                  );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.errorRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Create / Edit Dialog
// ---------------------------------------------------------------------------

void _showTaxonomyDialog(
  BuildContext context,
  TaxonomyType taxonomyType, {
  int? parentId,
  TaxonomyNode? existingNode,
}) {
  final isEditing = existingNode != null;
  final nameController =
      TextEditingController(text: isEditing ? existingNode.name : '');
  final descriptionController = TextEditingController(
      text: isEditing ? (existingNode.description ?? '') : '');

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(isEditing
          ? 'Edit ${taxonomyType.label}'
          : 'New ${taxonomyType.label}'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Name',
                hintText: 'Enter ${taxonomyType.label.toLowerCase()} name...',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            TextField(
              controller: descriptionController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Enter a brief description...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final name = nameController.text.trim();
            if (name.isEmpty) return;

            final provider = context.read<TaxonomyProvider>();

            if (isEditing) {
              provider.updateNode(existingNode.copyWith(
                name: name,
                description: descriptionController.text.trim().isNotEmpty
                    ? descriptionController.text.trim()
                    : null,
              ));
            } else {
              provider.createNode(TaxonomyNode(
                taxonomyType: taxonomyType,
                name: name,
                parentId: parentId,
                description: descriptionController.text.trim().isNotEmpty
                    ? descriptionController.text.trim()
                    : null,
              ));
            }

            Navigator.pop(ctx);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.skyBlue,
            foregroundColor: Colors.white,
          ),
          child: Text(isEditing ? 'Save' : 'Create'),
        ),
      ],
    ),
  );
}
