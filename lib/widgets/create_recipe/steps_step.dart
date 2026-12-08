import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'validators.dart';

/// The fields of one cooking step.
class StepFields {
  final text = TextEditingController();
  final photoLink = TextEditingController();

  void dispose() {
    text.dispose();
    photoLink.dispose();
  }
}

/// S5 step 3: the numbered cooking steps, each with an optional photo link.
class StepsStep extends StatelessWidget {
  const StepsStep({
    super.key,
    required this.steps,
    required this.onAdd,
    required this.onRemove,
  });

  final List<StepFields> steps;
  final VoidCallback onAdd;
  final ValueChanged<StepFields> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            key: ObjectKey(steps[i]),
            padding: const EdgeInsetsDirectional.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.createStepNumber(i + 1),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.createRemoveStep,
                      icon: const Icon(Icons.delete),
                      onPressed: () => onRemove(steps[i]),
                    ),
                  ],
                ),
                TextFormField(
                  controller: steps[i].text,
                  decoration: InputDecoration(
                    labelText: l10n.createInstructions,
                  ),
                  minLines: 2,
                  maxLines: null,
                  validator: (value) => requiredText(context, value),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: steps[i].photoLink,
                  decoration: InputDecoration(labelText: l10n.createPhotoLink),
                  keyboardType: TextInputType.url,
                  validator: (value) => optionalImageLink(context, value),
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l10n.createAddStep),
            onPressed: onAdd,
          ),
        ),
      ],
    );
  }
}
