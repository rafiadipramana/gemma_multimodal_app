import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gemma_multimodal_app/providers/chat_provider.dart';
import 'package:gemma_multimodal_app/themes/app_sizes.dart';
import 'package:gemma_multimodal_app/ui/widgets/chat_bubble.dart';
import 'package:gemma_multimodal_app/ui/widgets/chat_input_area.dart';
import 'package:gemma_multimodal_app/ui/widgets/image_preview_widget.dart';
import 'package:gemma_multimodal_app/ui/widgets/model_list.dart';
import 'package:gemma_multimodal_app/utils/text_style_num_extension.dart'; // Pastikan extension .bold ada

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Load models automatically when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getModels();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _getModels() {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    chatProvider.getModels();
  }

  void _scrollToBottom() {
    // Gunakan postFrameCallback agar aman dipanggil saat build process
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Listen to provider changes to rebuild the list
    final chatProvider = Provider.of<ChatProvider>(context);
    _scrollToBottom();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Gemma Multimodal App',
          style: 20.bold,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            /// ? Model Selector
            /// TODO 14: Display Model Selector
            const ModelList(),

            /// ? Chat List
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                itemCount: chatProvider.chatMessages.length,
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16, vertical: AppSizes.p12),
                itemBuilder: (context, index) {
                  final message = chatProvider.chatMessages[index];
                  return ChatBubble(message: message);
                },
              ),
            ),

            /// ? Selected Image Preview
            if (chatProvider.selectedImage != null)
              SelectedImagePreview(
                imageFile: File(chatProvider.selectedImage!.path),
                onRemove: chatProvider.clearImage,
              ),

            /// ? Input Area
            // Callback _scrollToBottom akan dipanggil saat user menekan send
            ChatInputArea(
              onMessageSent: _scrollToBottom,
            ),
          ],
        ),
      ),
    );
  }
}
