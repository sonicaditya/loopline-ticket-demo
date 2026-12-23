import 'package:flutter/material.dart';

import 'palette.dart';
import 'screens/shell.dart';
import 'state.dart';

void main() => runApp(LooplineApp(state: AppState()));

class LooplineApp extends StatelessWidget {
  const LooplineApp({super.key, required this.state});

  final AppState state;

  ThemeData _theme(Brightness brightness) {
    final palette = Palette.from(brightness);
    return ThemeData(
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Palette.red,
        brightness: brightness,
      ),
      scaffoldBackgroundColor: palette.background,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'Loopline ticket app',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        builder: (context, child) => DemoFrame(child: child!),
        home: const Shell(),
      ),
    );
  }
}

/// Adds the demo strip and, on wide windows, a phone-sized frame.
class DemoFrame extends StatelessWidget {
  const DemoFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final app = Column(
      children: [
        Material(
          color: Palette.plum,
          child: SafeArea(
            bottom: false,
            child: const SizedBox(
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  'Demo app, not a real railway',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: child,
          ),
        ),
      ],
    );
    if (media.size.width < 600) return app;

    final height = media.size.height < 880 ? media.size.height - 40 : 840.0;
    return ColoredBox(
      color: Palette.of(context).surround,
      child: Center(
        child: Container(
          width: 400,
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Palette.plum,
            borderRadius: BorderRadius.circular(36),
          ),
          padding: const EdgeInsets.all(8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: MediaQuery(
              data: media.copyWith(size: Size(384, height - 16)),
              child: app,
            ),
          ),
        ),
      ),
    );
  }
}
