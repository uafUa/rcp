import 'package:flutter/material.dart';
import '../models/shopping_list_item.dart';
import '../theme/app_colors.dart';

/// A shopping list item row with checkbox, name, amount, and source chain display.
class ShoppingListItemCard extends StatelessWidget {
  final ShoppingListItem item;
  final ValueChanged<bool?> onCheckChanged;

  const ShoppingListItemCard({
    super.key,
    required this.item,
    required this.onCheckChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.lightBlueGray, width: 2),
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: item.isPurchased,
            onChanged: onCheckChanged,
            activeColor: AppColors.sageGreen,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.ingredientName,
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkCharcoal,
                    decoration:
                        item.isPurchased ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),

                // Source chain
                if (item.sources.isNotEmpty)
                  _buildSourceChain(context, item.sources, isMobile),
              ],
            ),
          ),
          Text(
            '${_formatAmount(item.amount)} ${item.unit}',
            style: TextStyle(
              fontSize: isMobile ? 14 : 16,
              color: AppColors.mediumGray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSourceChain(
      BuildContext context, List<ShoppingListSource> sources, bool isMobile) {
    if (sources.length == 1) {
      return Padding(
        padding: EdgeInsets.only(left: isMobile ? 0 : 4),
        child: Row(
          children: [
            Icon(Icons.link,
                size: isMobile ? 10 : 12, color: AppColors.mediumGray),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                _sourceText(sources.first),
                style: TextStyle(
                  fontSize: isMobile ? 11 : 12,
                  color: AppColors.mediumGray,
                  fontStyle: FontStyle.italic,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    // Multiple sources — show badge that opens popover
    return InkWell(
      onTap: () => _showSourcesDialog(context, sources),
      child: Padding(
        padding: EdgeInsets.only(left: isMobile ? 0 : 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.paleSky,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'from ${sources.length} recipes',
                style: TextStyle(
                  fontSize: isMobile ? 10 : 11,
                  color: AppColors.skyBlue,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _sourceText(ShoppingListSource source) {
    if (source.parentRecipeName != null) {
      return 'from ${source.recipeName} \u2192 ${source.parentRecipeName}';
    }
    return 'from ${source.recipeName}';
  }

  void _showSourcesDialog(
      BuildContext context, List<ShoppingListSource> sources) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Used in recipes:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkCharcoal,
                ),
              ),
              const SizedBox(height: 12),
              ...sources.map((source) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.link,
                            size: 14, color: AppColors.mediumGray),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _sourceText(source),
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.mediumGray,
                            ),
                          ),
                        ),
                        Text(
                          _formatAmount(source.amount),
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.mediumGray,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatAmount(double amount) {
    if (amount == amount.roundToDouble()) return amount.toInt().toString();
    return amount.toStringAsFixed(1);
  }
}
