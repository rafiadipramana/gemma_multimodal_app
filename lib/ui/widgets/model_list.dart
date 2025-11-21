import 'package:flutter/material.dart';
import 'package:gemma_multimodal_app/models/llm_model.dart';
import 'package:gemma_multimodal_app/providers/chat_provider.dart';
import 'package:gemma_multimodal_app/themes/app_sizes.dart';
import 'package:gemma_multimodal_app/utils/theme_context_extension.dart';
import 'package:provider/provider.dart';

class ModelList extends StatelessWidget {
  const ModelList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, provider, child) {
        if (provider.availableModels.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(AppSizes.p16),
            child: Column(
              children: <Widget>[
                Text(
                  'No .task or .litertlm models found in "Android/data/.../files/models". Please place a model file there and restart.',
                  style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.error),
                  textAlign: TextAlign.center,
                ),
                ElevatedButton(
                  onPressed: () {
                    provider.getModels();
                  },
                  child: Text(
                    'Reload Models',
                  ),
                ),
              ],
            ),
          );
        }

        return SizedBox(
          height: 100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p16,
                  vertical: AppSizes.p8,
                ),
                child: Text(
                  'Available Models:',
                  style: context.textTheme.titleSmall,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: provider.availableModels.length,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                  itemBuilder: (context, index) {
                    final model = provider.availableModels[index];
                    final isSelected = model.path == provider.selectedModel?.path;
                    final isLoading = isSelected && model.status == LlmStatus.loading;

                    return Padding(
                      padding: EdgeInsets.only(right: AppSizes.p12),
                      child: ActionChip(
                        onPressed: () => provider.selectModel(model),
                        avatar: isLoading
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: context.colorScheme.onSurfaceVariant,
                                ),
                              )
                            : Icon(
                                model.status == LlmStatus.loaded ? Icons.check_circle : Icons.offline_bolt,
                                color: model.status == LlmStatus.loaded
                                    ? context.colorScheme.primary
                                    : context.colorScheme.onSurfaceVariant,
                              ),
                        label: Text(
                          model.name,
                          style: context.textTheme.labelLarge?.copyWith(
                            color: model.status == LlmStatus.loaded
                                ? context.colorScheme.primary
                                : context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        backgroundColor: isSelected
                            ? context.colorScheme.primaryContainer.withAlpha((0.5 * 255).toInt())
                            : context.colorScheme.surfaceContainerHigh,
                        side: BorderSide(
                          color: isSelected ? context.colorScheme.primary : Colors.transparent,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
