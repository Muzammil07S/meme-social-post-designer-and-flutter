import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../models/design.dart';
import '../../routes/app_routes.dart';
import '../designs/my_designs_screen.dart';

class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key});

  Widget _buildBgImage(String path, Color bg) {
    if (kIsWeb || path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (ctx, err, stack) => Container(color: bg),
      );
    }
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (ctx, err, stack) => Container(color: bg),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final text = (args?['text'] as String?) ?? '';
    final bottomText = args?['bottomText'] as String?;
    final size = (args?['size'] as double?) ?? 28;
    final color = (args?['color'] as Color?) ?? Colors.white;
    final bg = (args?['bg'] as Color?) ?? Colors.teal.shade700;
    final template = (args?['template'] as String?) ?? 'Custom Post';
    final icon = (args?['icon'] as IconData?) ?? Icons.article;
    final imageUrl = args?['image'] as String?;

    final isMeme = template.toLowerCase().contains('meme');
    final isQuote = template.toLowerCase().contains('quote');
    final isBirthday = template.toLowerCase().contains('birthday');
    final isSale = template.toLowerCase().contains('sale');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Design Preview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Share & Download',
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.share, arguments: args);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white24, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    if (imageUrl != null && imageUrl.isNotEmpty)
                      Positioned.fill(
                        child: _buildBgImage(imageUrl, bg),
                      ),
                    Positioned.fill(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        color: imageUrl != null ? Colors.black.withOpacity(0.35) : Colors.transparent,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(icon, size: 36, color: Colors.white70),
                                const SizedBox(width: 8),
                                Text(template, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 14)),
                              ],
                            ),

                            if (isMeme)
                              Text(
                                text.toUpperCase(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: size,
                                  color: color,
                                  fontWeight: FontWeight.bold,
                                  shadows: const [
                                    Shadow(blurRadius: 4, color: Colors.black, offset: Offset(2, 2)),
                                  ],
                                ),
                              )
                            else if (isQuote)
                              Column(
                                children: [
                                  const Text('“', style: TextStyle(fontSize: 36, color: Colors.white70, height: 0.5)),
                                  Text(
                                    text,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: size, color: color, fontStyle: FontStyle.italic),
                                  ),
                                  const Text('”', style: TextStyle(fontSize: 36, color: Colors.white70, height: 0.5)),
                                ],
                              )
                            else if (isBirthday)
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    text,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: size, color: color, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text('🎉 Happy Birthday! 🎂', style: TextStyle(color: Colors.white70)),
                                ],
                              )
                            else if (isSale)
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                    color: Colors.yellow,
                                    child: const Text('SPECIAL OFFER', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11)),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    text,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: size, color: color, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              )
                            else
                              Text(
                                text,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: size, color: color),
                              ),

                            if (isMeme && bottomText != null && bottomText.isNotEmpty)
                              Text(
                                bottomText.toUpperCase(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: size,
                                  color: color,
                                  fontWeight: FontWeight.bold,
                                  shadows: const [
                                    Shadow(blurRadius: 4, color: Colors.black, offset: Offset(2, 2)),
                                  ],
                                ),
                              )
                            else
                              const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00897B),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.save),
                    label: const Text('Save Design'),
                    onPressed: () {
                      final newDesign = Design(
                        id: DateTime.now().millisecondsSinceEpoch,
                        title: template.isNotEmpty ? template : 'Custom Design',
                        text: text,
                        bottomText: bottomText,
                        backgroundColorValue: bg.value,
                        textColorValue: color.value,
                        fontSize: size,
                        imageUrl: imageUrl,
                      );
                      MyDesignsScreen.designs.add(newDesign);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Design saved successfully!')),
                        );
                        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.share, color: Color(0xFF00897B)),
                    label: const Text('Share / Download', style: TextStyle(color: Color(0xFF00897B))),
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.share, arguments: args);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
