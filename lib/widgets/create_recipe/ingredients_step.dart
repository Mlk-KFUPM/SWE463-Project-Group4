import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'validators.dart';

/// The three text fields of one ingredient row.
class IngredientFields {
  final quantity = TextEditingController();
  final unit = TextEditingController();
  final name = TextEditingController();

  void dispose() {
    quantity.dispose();
    unit.dispose();
    name.dispose();
  }
}

/// S5 step 2: one row per ingredient (quantity, unit, name).
class IngredientsStep extends StatelessWidget {
  const IngredientsStep({
    super.key,
    required this.ingredients,
    required this.onAdd,
    required this.onRemove,
  });

  final List<IngredientFields> ingredients;
  final VoidCallback onAdd;
  final ValueChanged<IngredientFields> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        for (final ingredient in ingredients)
          Padding(
            // The key keeps each row's fields with the right row when one
            // above it is removed.
            key: ObjectKey(ingredient),
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: ingredient.quantity,
                    // Up to three lines so the error is not cut off in this
                    // narrow field.
                    decoration: InputDecoration(
                      labelText: l10n.createQuantity,
                      errorMaxLines: 3,
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) => positiveNumber(context, value),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: ingredient.unit,
                    decoration: InputDecoration(labelText: l10n.createUnit),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: ingredient.name,
                    decoration: InputDecoration(
                      labelText: l10n.createIngredient,
                    ),
                    validator: (value) => requiredText(context, value),
                  ),
                ),
                IconButton(
                  tooltip: l10n.createRemoveIngredient,
                  icon: const Icon(Icons.delete),
                  onPressed: () => onRemove(ingredient),
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l10n.createAddIngredient),
            onPressed: onAdd,
          ),
        ),
      ],
    );
  }
}
