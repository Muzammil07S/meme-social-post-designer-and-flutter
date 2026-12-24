import 'package:flutter/material.dart';
import '../../models/design.dart';
import '../../routes/app_routes.dart';
import '../../services/supabase_service.dart';
import '../designs/my_designs_screen.dart';

class ShareDownloadScreen extends StatefulWidget {
  const ShareDownloadScreen({super.key});

  @override
  State<ShareDownloadScreen> createState() => _ShareDownloadScreenState();
}

class _ShareDownloadScreenState extends State<ShareDownloadScreen> {
  bool _isSyncing = false;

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Share & Download'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Preview Display Card
            Container(
              height: 280,
              width: double.infinity,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  if (imageUrl != null && imageUrl.isNotEmpty)
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => Container(color: bg),
                        ),
                      ),
                    ),
                  Positioned.fill(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: imageUrl != null ? Colors.black.withOpacity(0.35) : Colors.transparent,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(icon, size: 28, color: Colors.white70),
                              const SizedBox(width: 8),
                              Text(template, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Text(
                            isMeme ? text.toUpperCase() : text,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: size,
                              color: color,
                              fontWeight: FontWeight.bold,
                              shadows: const [
                                Shadow(blurRadius: 4, color: Colors.black, offset: Offset(2, 2)),
                              ],
                            ),
                          ),
                          if (isMeme && bottomText != null)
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
                            const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Options List
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.teal,
                      child: Icon(Icons.download, color: Colors.white),
                    ),
                    title: const Text('Download / Save Locally'),
                    subtitle: const Text('Save meme post to device gallery & app collection'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      final newDesign = Design(
                        id: DateTime.now().millisecondsSinceEpoch,
                        title: template,
                        text: text,
                        bottomText: bottomText,
                        backgroundColorValue: bg.value,
                        textColorValue: color.value,
                        fontSize: size,
                        imageUrl: imageUrl,
                      );
                      MyDesignsScreen.designs.add(newDesign);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Downloaded and saved to My Designs!')),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.deepPurple,
                      child: Icon(Icons.cloud_upload, color: Colors.white),
                    ),
                    title: const Text('Upload to Supabase Cloud'),
                    subtitle: const Text('Sync design to database & cloud storage'),
                    trailing: _isSyncing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.chevron_right),
                    onTap: () async {
                      if (!SupabaseService.isLoggedIn) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please login to upload to Supabase Cloud'),
                          ),
                        );
                        Navigator.pushNamed(context, AppRoutes.auth);
                        return;
                      }

                      setState(() => _isSyncing = true);
                      try {
                        final newDesign = Design(
                          title: template,
                          text: text,
                          bottomText: bottomText,
                          backgroundColorValue: bg.value,
                          textColorValue: color.value,
                          fontSize: size,
                          imageUrl: imageUrl,
                        );
                        await SupabaseService.saveDesignToCloud(newDesign);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Successfully uploaded to Supabase Database!'),
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Upload failed: $e')),
                          );
                        }
                      } finally {
                        if (mounted) setState(() => _isSyncing = false);
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.green,
                      child: Icon(Icons.share, color: Colors.white),
                    ),
                    title: const Text('Share to Social Media'),
                    subtitle: const Text('Share via WhatsApp, Instagram, Facebook'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Share Meme Post'),
                          content: Text('Sharing: "$text"\n\nReady to post on Social Media!'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00897B),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.home),
                label: const Text('Return to Home'),
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
