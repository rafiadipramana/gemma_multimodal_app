import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gemma_multimodal_app/models/llm_model.dart';
import 'package:gemma_multimodal_app/themes/app_sizes.dart';
import 'package:gemma_multimodal_app/themes/app_radius.dart';
import 'package:gemma_multimodal_app/providers/chat_provider.dart';
import 'package:gemma_multimodal_app/utils/theme_context_extension.dart';

class ChatInputArea extends StatefulWidget {
  final VoidCallback onMessageSent;

  const ChatInputArea({
    super.key,
    required this.onMessageSent,
  });

  @override
  State<ChatInputArea> createState() => _ChatInputAreaState();
}

class _ChatInputAreaState extends State<ChatInputArea> {
  late final TextEditingController _chatController;

  @override
  void initState() {
    super.initState();
    _chatController = TextEditingController();
  }

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final String message = _chatController.text.trim();

    /// TODO 18 (Robustness): Add validation on UI side
    // 1. Validation: Don't send if empty AND no image selected
    if (message.isEmpty && chatProvider.selectedImage == null) return;

    // 2. Validation: Don't send if model not loaded or currently generating
    final isModelLoaded = chatProvider.selectedModel?.status == LlmStatus.loaded;
    if (!isModelLoaded || chatProvider.isGenerating) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select and load a model first.')),
      );
      return;
    }

    // 3. Send Prompt to Provider
    chatProvider.sendPrompt(message);

    _chatController.clear();

    // 4. Trigger scroll to bottom in parent
    widget.onMessageSent();
  }

  void _pickImageSource(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Photo Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  Provider.of<ChatProvider>(context, listen: false).pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  Provider.of<ChatProvider>(context, listen: false).pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);

    /// TODO 19 (Robustness): Determine UI State
    final isModelLoaded = chatProvider.selectedModel?.status == LlmStatus.loaded;
    final isReady = isModelLoaded && !chatProvider.isGenerating;

    return Padding(
      padding: const EdgeInsets.all(AppSizes.p16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          /// ? Add File Button
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: kMinInteractiveDimension,
              minHeight: kMinInteractiveDimension,
            ),
            child: InkWell(
              onTap: isReady ? () => _pickImageSource(context) : null,
              borderRadius: BorderRadius.circular(50),
              child: Ink(
                padding: const EdgeInsets.all(10),
                decoration: ShapeDecoration(
                  color: isReady ? context.colorScheme.tertiary : context.colorScheme.surfaceContainerHigh,
                  shape: const CircleBorder(),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.p12),

          /// ? Text Field
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
              child: TextField(
                controller: _chatController,
                minLines: 1,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                enabled: isReady, // Disable input if generating
                onTapOutside: (event) => FocusScope.of(context).unfocus(),
                decoration: InputDecoration(
                  hintText: isReady
                      ? 'Type your message...'
                      : (chatProvider.isGenerating ? 'Generating...' : 'Load model first'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: BorderSide(
                      color: context.colorScheme.tertiary,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    borderSide: BorderSide(
                      color: context.colorScheme.primary,
                    ),
                  ),
                  // Visual feedback when disabled
                  filled: !isReady,
                  fillColor: !isReady ? context.colorScheme.surfaceContainerHighest.withAlpha(100) : null,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.p12),

          /// ? Send Button
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: kMinInteractiveDimension,
              minHeight: kMinInteractiveDimension,
            ),
            child: InkWell(
              onTap: isReady ? _sendMessage : null,
              borderRadius: BorderRadius.circular(50),
              child: Ink(
                padding: const EdgeInsets.all(10),
                decoration: ShapeDecoration(
                  color: isReady ? context.colorScheme.primary : context.colorScheme.surfaceContainerHigh,
                  shape: const CircleBorder(),
                ),
                child: Icon(
                  Icons.send_rounded,
                  color: isReady ? Colors.white : context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
