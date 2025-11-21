import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gemma_multimodal_app/themes/app_sizes.dart';
import 'package:gemma_multimodal_app/themes/app_radius.dart';
import 'package:gemma_multimodal_app/models/chat_message.dart';
import 'package:gemma_multimodal_app/utils/theme_context_extension.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.p8),
      child: Row(
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (!message.isUser)
            Padding(
              padding: const EdgeInsets.only(right: AppSizes.p8),
              child: CircleAvatar(
                backgroundColor: theme.primary,
                child: Text(
                  'AI',
                  style: TextStyle(
                    color: theme.onPrimary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),

          Flexible(
            child: Column(
              crossAxisAlignment: message.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                // Display Image if present
                if (message.imagePath != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.p8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Image.file(
                        File(message.imagePath!),
                        width: 150,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                // Display Text Bubble
                Container(
                  padding: const EdgeInsets.all(AppSizes.p12),
                  decoration: BoxDecoration(
                    color: message.isUser ? theme.primaryContainer : theme.surfaceContainerHigh,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(message.isUser ? AppRadius.lg : AppRadius.md),
                      topRight: Radius.circular(message.isUser ? AppRadius.md : AppRadius.lg),
                      bottomLeft: const Radius.circular(AppRadius.lg),
                      bottomRight: const Radius.circular(AppRadius.lg),
                    ),
                  ),
                  child: Text(
                    message.text,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: message.isUser ? theme.onPrimaryContainer : theme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (message.isUser) // User Avatar
            Padding(
              padding: const EdgeInsets.only(left: AppSizes.p8),
              child: CircleAvatar(
                backgroundColor: theme.tertiary,
                child: Text(
                  'Me',
                  style: TextStyle(
                    color: theme.onTertiary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
