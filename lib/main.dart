import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gemma_multimodal_app/themes/app_theme.dart';
import 'package:gemma_multimodal_app/providers/chat_provider.dart';
import 'package:gemma_multimodal_app/ui/screens/chat_screen.dart';

void main() {
  runApp(const GemmaMultimodalApp());
}

class GemmaMultimodalApp extends StatelessWidget {
  const GemmaMultimodalApp({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = TextTheme.of(context);
    final AppTheme appTheme = AppTheme(textTheme);
    return ChangeNotifierProvider(
      create: (context) => ChatProvider(),
      child: MaterialApp(
        title: 'Gemma Multimodal App',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.light,
        theme: appTheme.light(),
        darkTheme: appTheme.dark(),
        highContrastTheme: appTheme.lightHighContrast(),
        highContrastDarkTheme: appTheme.darkHighContrast(),
        home: const ChatScreen(),
      ),
    );
  }
}
