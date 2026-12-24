import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../routes/app_routes.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _controller = TextEditingController(text: 'Your text here');
  final _bottomController = TextEditingController(text: 'Bottom text');
  final _customUrlController = TextEditingController();

  double _fontSize = 28;
  Color _textColor = Colors.white;
  Color _bgColor = Colors.teal.shade700;
  String _activeTool = 'Text'; // 'Text', 'Stickers', 'Filters', 'Background', 'Font styles'
  String _fontStyle = 'Regular'; // 'Regular', 'Bold Impact', 'Serif', 'Monospace', 'Cursive', 'Italic'
  String _activeFilter = 'Normal'; // 'Normal', 'Vintage', 'Neon', 'Sunset', 'Dark'

  bool _initialized = false;

  // --- IMAGE SELECTION PART ---
  String _bgImageUrl = 'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?w=800';
  String? _localImagePath;
  Uint8List? _localImageBytes;
  bool _useImage = true;

  final ImagePicker _picker = ImagePicker();

  static const List<String> _presetBgImages = [
    'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?w=800',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=800',
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=800',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=800',
  ];

  static const List<Color> _paletteColors = [
    Color(0xFF00897B), // Teal
    Colors.white,
    Colors.amber,
    Colors.orange,
    Colors.black,
    Colors.pink,
    Colors.purple,
    Colors.blue,
  ];

  static const List<Color> _bgColors = [
    Color(0xFF00897B),
    Colors.deepPurple,
    Colors.black,
    Colors.blueGrey,
    Colors.indigo,
    Colors.redAccent,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments as Map?;
      if (args != null && args.containsKey('color') && args['color'] is Color) {
        _bgColor = args['color'] as Color;
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _bottomController.dispose();
    _customUrlController.dispose();
    super.dispose();
  }

  // Pick Image from Gallery
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _localImageBytes = bytes;
            _localImagePath = pickedFile.path;
            _useImage = true;
          });
        } else {
          setState(() {
            _localImagePath = pickedFile.path;
            _localImageBytes = null;
            _useImage = true;
          });
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Custom background image selected!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  TextStyle _getTextStyle() {
    TextStyle style = TextStyle(
      fontSize: _fontSize,
      color: _textColor,
    );

    switch (_fontStyle) {
      case 'Bold Impact':
        return style.copyWith(
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          shadows: const [Shadow(blurRadius: 4, color: Colors.black, offset: Offset(2, 2))],
        );
      case 'Serif':
        return style.copyWith(
          fontFamily: 'serif',
          fontWeight: FontWeight.w600,
        );
      case 'Monospace':
        return style.copyWith(
          fontFamily: 'monospace',
          letterSpacing: 1.1,
        );
      case 'Cursive':
        return style.copyWith(
          fontStyle: FontStyle.italic,
        );
      case 'Italic':
        return style.copyWith(
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.bold,
        );
      case 'Regular':
      default:
        return style.copyWith(
          fontWeight: FontWeight.bold,
        );
    }
  }

  Color _getFilterOverlayColor() {
    switch (_activeFilter) {
      case 'Vintage':
        return Colors.amber.withOpacity(0.25);
      case 'Neon':
        return Colors.purpleAccent.withOpacity(0.25);
      case 'Sunset':
        return Colors.deepOrangeAccent.withOpacity(0.3);
      case 'Dark':
        return Colors.black.withOpacity(0.45);
      case 'Normal':
      default:
        return Colors.transparent;
    }
  }

  Widget _buildCanvasBackground() {
    if (!_useImage) {
      return Container(color: _bgColor);
    }

    if (kIsWeb && _localImageBytes != null) {
      return Image.memory(
        _localImageBytes!,
        fit: BoxFit.cover,
      );
    }

    if (_localImagePath != null && _localImagePath!.isNotEmpty && !kIsWeb) {
      return Image.file(
        File(_localImagePath!),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(color: _bgColor),
      );
    }

    return Image.network(
      _bgImageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: _bgColor,
          child: const Center(child: CircularProgressIndicator(color: Colors.white)),
        );
      },
      errorBuilder: (context, error, stackTrace) => Container(color: _bgColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final name = (args?['name'] as String?) ?? 'New Design';
    final icon = (args?['icon'] as IconData?) ?? (
      name.toLowerCase().contains('meme') ? Icons.emoji_emotions :
      name.toLowerCase().contains('quote') ? Icons.format_quote :
      name.toLowerCase().contains('birthday') ? Icons.cake :
      name.toLowerCase().contains('sale') ? Icons.local_offer :
      name.toLowerCase().contains('motivation') ? Icons.bolt : Icons.article
    );

    final isMeme = name.toLowerCase().contains('meme');
    final isQuote = name.toLowerCase().contains('quote');
    final isBirthday = name.toLowerCase().contains('birthday');
    final isSale = name.toLowerCase().contains('sale');

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: Text('Edit: $name'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, size: 24),
            tooltip: 'Share & Download',
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.share,
              arguments: {
                'text': _controller.text,
                'bottomText': isMeme ? _bottomController.text : null,
                'size': _fontSize,
                'color': _textColor,
                'bg': _bgColor,
                'template': name,
                'icon': icon,
                'image': _useImage ? (_localImagePath ?? _bgImageUrl) : null,
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.check, size: 28),
            tooltip: 'Preview & Save',
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.preview,
              arguments: {
                'text': _controller.text,
                'bottomText': isMeme ? _bottomController.text : null,
                'size': _fontSize,
                'color': _textColor,
                'bg': _bgColor,
                'template': name,
                'icon': icon,
                'image': _useImage ? (_localImagePath ?? _bgImageUrl) : null,
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Post Design Canvas Box
            Container(
              margin: const EdgeInsets.all(16),
              height: 290,
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: _bgColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Background Image Widget
                  Positioned.fill(
                    child: _buildCanvasBackground(),
                  ),

                  // Dark Overlay for legibility
                  if (_useImage)
                    Positioned.fill(
                      child: Container(color: Colors.black.withOpacity(0.30)),
                    ),

                  // Filter Overlay
                  Positioned.fill(
                    child: Container(color: _getFilterOverlayColor()),
                  ),

                  // Post Content Text & Icons
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(icon, size: 30, color: Colors.white70),
                              const SizedBox(width: 8),
                              Text(name, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 13)),
                            ],
                          ),

                          if (isMeme)
                            Text(
                              _controller.text.toUpperCase(),
                              textAlign: TextAlign.center,
                              style: _getTextStyle(),
                            )
                          else if (isQuote)
                            Column(
                              children: [
                                const Text('“', style: TextStyle(fontSize: 32, color: Colors.white70, height: 0.5)),
                                Text(
                                  _controller.text,
                                  textAlign: TextAlign.center,
                                  style: _getTextStyle(),
                                ),
                                const Text('”', style: TextStyle(fontSize: 32, color: Colors.white70, height: 0.5)),
                              ],
                            )
                          else if (isBirthday)
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _controller.text,
                                  textAlign: TextAlign.center,
                                  style: _getTextStyle(),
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
                                  _controller.text,
                                  textAlign: TextAlign.center,
                                  style: _getTextStyle(),
                                ),
                              ],
                            )
                          else
                            Text(
                              _controller.text,
                              textAlign: TextAlign.center,
                              style: _getTextStyle(),
                            ),

                          if (isMeme)
                            Text(
                              _bottomController.text.toUpperCase(),
                              textAlign: TextAlign.center,
                              style: _getTextStyle(),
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

            // Modern Floating Bottom Control Panel
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top Toolbar Items Row
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildToolTab(
                          id: 'Text',
                          label: 'Text',
                          icon: const Text('T', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF00897B))),
                        ),
                        const SizedBox(width: 8),
                        _buildToolTab(
                          id: 'Stickers',
                          label: 'Stickers',
                          iconWidget: const Icon(Icons.auto_awesome_outlined, size: 22, color: Colors.grey),
                          onTapCustom: () async {
                            final sticker = await Navigator.pushNamed(context, AppRoutes.stickers);
                            if (sticker != null && sticker is String) {
                              setState(() {
                                _controller.text = '${_controller.text} $sticker';
                              });
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildToolTab(
                          id: 'Filters',
                          label: 'Filters',
                          iconWidget: const Icon(Icons.tune, size: 22, color: Colors.grey),
                        ),
                        const SizedBox(width: 8),
                        _buildToolTab(
                          id: 'Background',
                          label: 'Background',
                          iconWidget: const Icon(Icons.image_outlined, size: 22, color: Colors.grey),
                        ),
                        const SizedBox(width: 8),
                        _buildToolTab(
                          id: 'Font styles',
                          label: 'Font styles',
                          iconWidget: const Text('Aa', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
                        ),
                        const SizedBox(width: 12),

                        // Quick Color Palette Dots on the Right
                        Row(
                          children: _paletteColors.map((c) {
                            final isSelected = _textColor.value == c.value;
                            return GestureDetector(
                              onTap: () => setState(() => _textColor = c),
                              child: Container(
                                margin: const EdgeInsets.only(right: 6),
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected ? const Color(0xFF00897B) : Colors.black12,
                                    width: isSelected ? 2.5 : 1,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Dynamic Control Section for Selected Tool
                  _buildActiveToolControls(isMeme),

                  const SizedBox(height: 16),

                  // Big Action Button: "+ Add Caption"
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00897B),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 22),
                      label: const Text(
                        'Add Caption',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        setState(() {
                          _activeTool = 'Text';
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Type your caption in the text box!'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolTab({
    required String id,
    required String label,
    Widget? icon,
    Widget? iconWidget,
    VoidCallback? onTapCustom,
  }) {
    final isSelected = _activeTool == id;
    return GestureDetector(
      onTap: onTapCustom ?? () => setState(() => _activeTool = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE0F2F1) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            iconWidget ?? (icon ?? const SizedBox()),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? const Color(0xFF00897B) : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveToolControls(bool isMeme) {
    switch (_activeTool) {
      case 'Background':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Enable Image Background:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
                Switch(
                  value: _useImage,
                  activeColor: const Color(0xFF00897B),
                  onChanged: (v) => setState(() => _useImage = v),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Select Image Button from User Gallery
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00897B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.add_a_photo),
                label: const Text('Pick Image from Gallery / Storage', style: TextStyle(fontWeight: FontWeight.bold)),
                onPressed: _pickImageFromGallery,
              ),
            ),

            const SizedBox(height: 16),
            const Text('Or Select Preset Background:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
            const SizedBox(height: 8),
            SizedBox(
              height: 70,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _presetBgImages.length,
                itemBuilder: (context, index) {
                  final img = _presetBgImages[index];
                  final isSelected = _bgImageUrl == img && _useImage && _localImagePath == null;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _bgImageUrl = img;
                      _localImagePath = null;
                      _localImageBytes = null;
                      _useImage = true;
                    }),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      width: 70,
                      height: 70,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF00897B) : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: Image.network(img, fit: BoxFit.cover),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            const Text('Solid Color Background:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
            const SizedBox(height: 8),
            Row(
              children: _bgColors.map((c) {
                final isSelected = _bgColor.value == c.value && !_useImage;
                return GestureDetector(
                  onTap: () => setState(() {
                    _bgColor = c;
                    _useImage = false;
                  }),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? const Color(0xFF00897B) : Colors.black12,
                        width: isSelected ? 3 : 1,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );

      case 'Filters':
        final filters = ['Normal', 'Vintage', 'Neon', 'Sunset', 'Dark'];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Photo Filters:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: filters.map((f) {
                final isSelected = _activeFilter == f;
                return ChoiceChip(
                  label: Text(f),
                  selected: isSelected,
                  selectedColor: const Color(0xFFE0F2F1),
                  labelStyle: TextStyle(
                    color: isSelected ? const Color(0xFF00897B) : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (val) {
                    if (val) setState(() => _activeFilter = f);
                  },
                );
              }).toList(),
            ),
          ],
        );

      case 'Font styles':
        final fontStyles = ['Regular', 'Bold Impact', 'Serif', 'Monospace', 'Cursive', 'Italic'];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Font Style & Typography:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: fontStyles.map((style) {
                final isSelected = _fontStyle == style;
                return ChoiceChip(
                  label: Text(style),
                  selected: isSelected,
                  selectedColor: const Color(0xFFE0F2F1),
                  labelStyle: TextStyle(
                    color: isSelected ? const Color(0xFF00897B) : Colors.black87,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (val) {
                    if (val) setState(() => _fontStyle = style);
                  },
                );
              }).toList(),
            ),
          ],
        );

      case 'Text':
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: isMeme ? 'Top Text' : 'Caption Text',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => _controller.clear(),
                ),
              ),
              onChanged: (v) => setState(() {}),
            ),
            if (isMeme) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _bottomController,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'Bottom Text',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => _bottomController.clear(),
                  ),
                ),
                onChanged: (v) => setState(() {}),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Text Size:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Expanded(
                  child: Slider(
                    value: _fontSize,
                    min: 14,
                    max: 60,
                    activeColor: const Color(0xFF00897B),
                    onChanged: (v) => setState(() => _fontSize = v),
                  ),
                ),
                Text('${_fontSize.toInt()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        );
    }
  }
}
