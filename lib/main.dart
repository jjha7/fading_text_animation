import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

void main() => runApp(const Root());

class Root extends StatefulWidget {
  const Root({super.key});
  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  ThemeMode _mode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fading Text Animation',
      themeMode: _mode,
      // ✅ Use ColorScheme.fromSeed and set brightness here (don’t also set ThemeData.brightness)
      theme: ThemeData(
        colorScheme:
            ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.light),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme:
            ColorScheme.fromSeed(seedColor: Colors.blueGrey, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: HomeScreen(
        onToggleTheme: _toggleTheme,
        isDark: _mode == ThemeMode.dark,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  final VoidCallback onToggleTheme;
  final bool isDark;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _pageController = PageController();
  final _pageKeys = [
    GlobalKey<FadePageState>(),
    GlobalKey<FadePageState>(),
  ];
  int _pageIndex = 0;

  Color _textColor = Colors.blue;

  Future<void> _pickColor() async {
    Color temp = _textColor;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pick text color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: temp,
            onColorChanged: (c) => temp = c,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              setState(() => _textColor = temp);
              Navigator.pop(ctx);
            },
            child: const Text('Apply'),
          )
        ],
      ),
    );
  }

  void _toggleCurrentPageFade() {
    _pageKeys[_pageIndex].currentState?.toggleVisibility();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Fading Text • Page ${_pageIndex + 1}'),
        actions: [
          IconButton(
            tooltip: 'Pick text color',
            onPressed: _pickColor,
            icon: const Icon(Icons.palette),
          ),
          IconButton(
            tooltip: isDark ? 'Switch to Day Mode' : 'Switch to Night Mode',
            onPressed: widget.onToggleTheme,
            icon: Icon(isDark ? Icons.wb_sunny : Icons.dark_mode),
          ),
        ],
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (i) => setState(() => _pageIndex = i),
        children: [
          FadePage(
            key: _pageKeys[0],
            label: 'Hello, Flutter!',
            duration: const Duration(seconds: 1), // Page 1: 1s fade
            curve: Curves.linear,
            textColor: _textColor,
          ),
          FadePage(
            key: _pageKeys[1],
            label: 'Second Screen Fade',
            duration: const Duration(milliseconds: 2500), // Page 2: slower
            curve: Curves.easeInOut,
            textColor: _textColor,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggleCurrentPageFade,
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}

class FadePage extends StatefulWidget {
  const FadePage({
    super.key,
    required this.label,
    required this.duration,
    required this.curve,
    required this.textColor,
  });

  final String label;
  final Duration duration;
  final Curve curve;
  final Color textColor;

  @override
  State<FadePage> createState() => FadePageState();
}

class FadePageState extends State<FadePage> {
  bool _isVisible = true;
  bool _showFrame = false;

  void toggleVisibility() {
    setState(() => _isVisible = !_isVisible);
  }

  @override
  Widget build(BuildContext context) {
    final txt = GestureDetector(
      onTap: toggleVisibility, // also toggle on tap
      child: AnimatedOpacity(
        opacity: _isVisible ? 1.0 : 0.0,
        duration: widget.duration,
        curve: widget.curve,
        child: Text(
          widget.label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: widget.textColor,
          ),
        ),
      ),
    );

    final image = Container(
      decoration: _showFrame
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(width: 3),
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          'https://picsum.photos/seed/flutter/400/220',
          width: 260,
          height: 160,
          fit: BoxFit.cover,
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            txt,
            const SizedBox(height: 24),
            SwitchListTile(
              title: const Text('Show frame around image'),
              value: _showFrame,
              onChanged: (v) => setState(() => _showFrame = v),
            ),
            const SizedBox(height: 8),
            image,
            const SizedBox(height: 16),
            Text(
              'Tap the text to toggle fade • FAB to play • Swipe for page 2',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
