import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_confetti/flutter_confetti.dart';

void main() {
  runApp(const SuccessFlowApp());
}

enum SuccessUiState { idle, loading, success }

enum CelebrationStyle { burst, stars, fireworks, schoolPride }

class SuccessFlowController {
  SuccessFlowController({
    required this.onResultVisible,
    required this.onConfetti,
  });

  final ValueNotifier<SuccessUiState> state =
      ValueNotifier<SuccessUiState>(SuccessUiState.idle);
  final VoidCallback onResultVisible;
  final Future<void> Function() onConfetti;

  int _runToken = 0;
  bool _disposed = false;

  bool get isLoading => state.value == SuccessUiState.loading;

  Future<void> startFlow() async {
    if (_disposed || state.value == SuccessUiState.loading) {
      return;
    }

    _runToken++;
    final int token = _runToken;
    state.value = SuccessUiState.loading;

    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!_isRunCurrent(token)) {
      return;
    }

    state.value = SuccessUiState.success;
    onResultVisible();

    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!_isRunCurrent(token)) {
      return;
    }

    await onConfetti();
  }

  void reset() {
    if (_disposed) {
      return;
    }
    _runToken++;
    state.value = SuccessUiState.idle;
  }

  bool _isRunCurrent(int token) => !_disposed && token == _runToken;

  void dispose() {
    _disposed = true;
    _runToken++;
    state.dispose();
  }
}

class SuccessFlowApp extends StatelessWidget {
  const SuccessFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Result Success Flow',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF16A34A)),
      ),
      home: const SuccessFlowScreen(),
    );
  }
}

class SuccessFlowScreen extends StatefulWidget {
  const SuccessFlowScreen({super.key});

  @override
  State<SuccessFlowScreen> createState() => _SuccessFlowScreenState();
}

class _SuccessFlowScreenState extends State<SuccessFlowScreen>
    with TickerProviderStateMixin {
  static const ConfettiOptions _burstOptions = ConfettiOptions(
    particleCount: 240,
    spread: 360,
    ticks: 300,
    gravity: 0.95,
    startVelocity: 52,
    decay: 0.9,
    scalar: 1.25,
    x: 0.5,
    y: 0.5,
    colors: <Color>[
      Color(0xFFEF476F),
      Color(0xFFFF9F1C),
      Color(0xFFFFD166),
      Color(0xFF06D6A0),
      Color(0xFF4CC9F0),
      Color(0xFF4361EE),
      Color(0xFF9B5DE5),
    ],
  );
  static const ConfettiOptions _smoothDropOptions = ConfettiOptions(
    particleCount: 150,
    angle: 270,
    spread: 45,
    ticks: 260,
    gravity: 1.05,
    startVelocity: 22,
    decay: 0.94,
    scalar: 1.1,
    x: 0.5,
    y: 0,
    colors: <Color>[
      Color(0xFF5EC8FF),
      Color(0xFF80ED99),
      Color(0xFFFFD166),
      Color(0xFFFF8FA3),
      Color(0xFFBDB2FF),
    ],
  );
  static const ConfettiOptions _starsOptions = ConfettiOptions(
    particleCount: 200,
    spread: 360,
    ticks: 280,
    gravity: 0.82,
    startVelocity: 48,
    decay: 0.91,
    scalar: 1.3,
    x: 0.5,
    y: 0.5,
    colors: <Color>[
      Color(0xFFFFE066),
      Color(0xFFFFC300),
      Color(0xFFFFD166),
      Color(0xFFFFA600),
      Color(0xFFFF7B00),
    ],
  );
  static const ConfettiOptions _fireworksOptions = ConfettiOptions(
    particleCount: 270,
    spread: 360,
    ticks: 320,
    gravity: 0.7,
    startVelocity: 62,
    decay: 0.89,
    scalar: 1.2,
    x: 0.5,
    y: 0.5,
    colors: <Color>[
      Color(0xFF7B2CBF),
      Color(0xFF5A189A),
      Color(0xFF3C096C),
      Color(0xFFF72585),
      Color(0xFF4CC9F0),
      Color(0xFFFF9F1C),
    ],
  );
  static const List<Color> _schoolPrideColors = <Color>[
    Color(0xFFBB0000),
    Color(0xFFFFFFFF),
  ];
  static const ConfettiOptions _schoolPrideLeftOptions = ConfettiOptions(
    particleCount: 2,
    angle: 60,
    spread: 55,
    x: 0,
    y: 1,
    colors: _schoolPrideColors,
  );
  static const ConfettiOptions _schoolPrideRightOptions = ConfettiOptions(
    particleCount: 2,
    angle: 120,
    spread: 55,
    x: 1,
    y: 1,
    colors: _schoolPrideColors,
  );

  late final ConfettiController _confettiController;
  late final ConfettiController _smoothConfettiController;
  late final ConfettiController _leftConfettiController;
  late final ConfettiController _rightConfettiController;
  late final AnimationController _iconPulseController;
  late final Animation<double> _iconPulse;
  late final SuccessFlowController _flowController;
  CelebrationStyle _activeStyle = CelebrationStyle.burst;
  Timer? _schoolPrideTimer;
  int _confettiRunId = 0;
  bool _isFirstCelebrationInFlow = true;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController();
    _smoothConfettiController = ConfettiController();
    _leftConfettiController = ConfettiController();
    _rightConfettiController = ConfettiController();
    _iconPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
      reverseDuration: const Duration(milliseconds: 380),
    );
    _iconPulse = Tween<double>(begin: 0.84, end: 1.18).animate(
      CurvedAnimation(
        parent: _iconPulseController,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInOut,
      ),
    );
    _flowController = SuccessFlowController(
      onResultVisible: _playIconPulse,
      onConfetti: _playConfetti,
    );
  }

  @override
  void dispose() {
    _flowController.dispose();
    _stopAllConfetti();
    _iconPulseController.dispose();
    super.dispose();
  }

  Future<void> _playConfetti() async {
    final int runId = ++_confettiRunId;
    _stopAllConfetti();

    if (_activeStyle == CelebrationStyle.schoolPride) {
      await _playSchoolPrideConfetti(runId);
      return;
    }

    if (_activeStyle == CelebrationStyle.burst && _isFirstCelebrationInFlow) {
      _isFirstCelebrationInFlow = false;
      await _playSmoothDropConfetti(runId);
      return;
    }

    _isFirstCelebrationInFlow = false;
    _confettiController.launch();
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (runId != _confettiRunId) return;
    _confettiController.launch();
    await Future<void>.delayed(const Duration(milliseconds: 3400));
    if (runId != _confettiRunId) return;
    _confettiController.kill();
  }

  Future<void> _playSchoolPrideConfetti(int runId) async {
    final Completer<void> completer = Completer<void>();
    const int frameTime = 1000 ~/ 24;
    final int total = 5000 ~/ frameTime;
    int progress = 0;

    _schoolPrideTimer = Timer.periodic(
      const Duration(milliseconds: frameTime),
      (Timer timer) {
        if (runId != _confettiRunId) {
          timer.cancel();
          if (!completer.isCompleted) completer.complete();
          return;
        }
        progress++;
        if (progress >= total) {
          timer.cancel();
          _leftConfettiController.kill();
          _rightConfettiController.kill();
          if (!completer.isCompleted) completer.complete();
          return;
        }
        _leftConfettiController.launch();
        _rightConfettiController.launch();
      },
    );

    await completer.future;
  }

  Future<void> _playSmoothDropConfetti(int runId) async {
    setState(() {
      _activeStyle = CelebrationStyle.burst;
    });
    _smoothConfettiController.launch();
    await Future<void>.delayed(const Duration(milliseconds: 260));
    if (runId != _confettiRunId) return;
    _smoothConfettiController.launch();
    await Future<void>.delayed(const Duration(milliseconds: 2600));
    if (runId != _confettiRunId) return;
    _smoothConfettiController.kill();
  }

  void _playIconPulse() {
    _iconPulseController.forward(from: 0).then((_) {
      if (mounted) {
        _iconPulseController.reverse();
      }
    });
  }

  void _tryAgain() {
    _stopAllConfetti();
    _iconPulseController.reset();
    _activeStyle = CelebrationStyle.burst;
    _isFirstCelebrationInFlow = true;
    _flowController.reset();
  }

  Future<void> _playStyle(CelebrationStyle style) async {
    if (_flowController.state.value != SuccessUiState.success) {
      return;
    }
    setState(() {
      _activeStyle = style;
    });
    _playIconPulse();
    await _playConfetti();
  }

  ConfettiOptions get _activeOptions {
    return switch (_activeStyle) {
      CelebrationStyle.burst => _burstOptions,
      CelebrationStyle.stars => _starsOptions,
      CelebrationStyle.fireworks => _fireworksOptions,
      CelebrationStyle.schoolPride => _burstOptions,
    };
  }

  ConfettiParticle _buildParticle(int index) {
    return switch (_activeStyle) {
      CelebrationStyle.burst => index % 3 == 0 ? Star() : Circle(),
      CelebrationStyle.stars => Star(),
      CelebrationStyle.fireworks => index.isEven ? Star() : Square(),
      CelebrationStyle.schoolPride => index.isEven ? Square() : Circle(),
    };
  }

  void _stopAllConfetti() {
    _schoolPrideTimer?.cancel();
    _schoolPrideTimer = null;
    _confettiController.kill();
    _smoothConfettiController.kill();
    _leftConfettiController.kill();
    _rightConfettiController.kill();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: ValueListenableBuilder<SuccessUiState>(
                valueListenable: _flowController.state,
                builder: (BuildContext context, SuccessUiState state, _) {
                  return Column(
                    children: <Widget>[
                      const SizedBox(height: 40),
                      Text(
                        'Check Your Result',
                        textAlign: TextAlign.center,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                  letterSpacing: 0.2,
                                ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state == SuccessUiState.loading
                            ? 'Processing your result...'
                            : state == SuccessUiState.success
                                ? 'Result is ready and verified.'
                                : 'Tap below to check your result.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF475467),
                              height: 1.5,
                            ),
                      ),
                      const Spacer(),
                      _ResultCard(
                        state: state,
                        iconPulse: _iconPulse,
                        successTitle: 'Result Successful',
                        selectedStyle: _activeStyle,
                        onStyleTap: _playStyle,
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: state == SuccessUiState.loading
                              ? null
                              : state == SuccessUiState.success
                                  ? _tryAgain
                                  : _flowController.startFlow,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                const Color(0xFF16A34A).withValues(alpha: 0.45),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            switch (state) {
                              SuccessUiState.idle => 'Show Result',
                              SuccessUiState.loading => 'Processing...',
                              SuccessUiState.success => 'Try Again',
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Confetti(
                controller: _confettiController,
                options: _activeOptions,
                particleBuilder: _buildParticle,
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Confetti(
                controller: _smoothConfettiController,
                options: _smoothDropOptions,
                particleBuilder: (int index) =>
                    index.isEven ? Circle() : Square(),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Confetti(
                controller: _leftConfettiController,
                options: _schoolPrideLeftOptions,
                particleBuilder: (int index) =>
                    index.isEven ? Square() : Circle(),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Confetti(
                controller: _rightConfettiController,
                options: _schoolPrideRightOptions,
                particleBuilder: (int index) =>
                    index.isEven ? Square() : Circle(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.state,
    required this.iconPulse,
    required this.successTitle,
    required this.selectedStyle,
    required this.onStyleTap,
  });

  final SuccessUiState state;
  final Animation<double> iconPulse;
  final String successTitle;
  final CelebrationStyle selectedStyle;
  final Future<void> Function(CelebrationStyle style) onStyleTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFEAECF0)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 30,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (Widget child, Animation<double> animation) {
          final Animation<double> scale =
              Tween<double>(begin: 0.9, end: 1).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          );
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: scale, child: child),
          );
        },
        child: switch (state) {
          SuccessUiState.idle => const _IdleBody(key: ValueKey<String>('idle')),
          SuccessUiState.loading =>
            const _LoadingBody(key: ValueKey<String>('loading')),
          SuccessUiState.success => _SuccessBody(
              key: const ValueKey<String>('success'),
              iconPulse: iconPulse,
              title: successTitle,
              selectedStyle: selectedStyle,
              onStyleTap: onStyleTap,
            ),
        },
      ),
    );
  }
}

class _IdleBody extends StatelessWidget {
  const _IdleBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: const Color(0xFFF2F4F7),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.receipt_long_rounded,
            size: 42,
            color: Color(0xFF475467),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Ready to Check',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF101828),
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'We will process your request and reveal the final result with confirmation.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF667085),
                height: 1.45,
              ),
        ),
      ],
    );
  }
}

class _LoadingBody extends StatelessWidget {
  const _LoadingBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: <Widget>[
        _ShimmerBlock(
          width: 112,
          height: 112,
          borderRadius: 56,
        ),
        SizedBox(height: 24),
        _ShimmerBlock(
          width: 210,
          height: 18,
          borderRadius: 8,
        ),
        SizedBox(height: 12),
        _ShimmerBlock(
          width: 260,
          height: 14,
          borderRadius: 8,
        ),
        SizedBox(height: 8),
        _ShimmerBlock(
          width: 220,
          height: 14,
          borderRadius: 8,
        ),
        SizedBox(height: 18),
        Text(
          'Processing your result...',
          style: TextStyle(
            color: Color(0xFF667085),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _SuccessBody extends StatelessWidget {
  const _SuccessBody({
    super.key,
    required this.iconPulse,
    required this.title,
    required this.selectedStyle,
    required this.onStyleTap,
  });

  final Animation<double> iconPulse;
  final String title;
  final CelebrationStyle selectedStyle;
  final Future<void> Function(CelebrationStyle style) onStyleTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        AnimatedBuilder(
          animation: iconPulse,
          builder: (BuildContext context, Widget? child) {
            return Transform.scale(scale: iconPulse.value, child: child);
          },
          child: Container(
            width: 148,
            height: 148,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFFE8FFF1), Color(0xFFD4F7E4)],
              ),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x4D22C55E),
                  blurRadius: 46,
                  spreadRadius: 8,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 102,
              color: Color(0xFF16A34A),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Your result has been confirmed successfully. You can continue now.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF667085),
                height: 1.45,
              ),
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _AnimationChip(
              label: 'Burst',
              icon: Icons.bolt_rounded,
              isSelected: selectedStyle == CelebrationStyle.burst,
              onTap: () => onStyleTap(CelebrationStyle.burst),
            ),
            _AnimationChip(
              label: 'Stars',
              icon: Icons.star_rounded,
              isSelected: selectedStyle == CelebrationStyle.stars,
              onTap: () => onStyleTap(CelebrationStyle.stars),
            ),
            _AnimationChip(
              label: 'Fireworks',
              icon: Icons.auto_awesome_rounded,
              isSelected: selectedStyle == CelebrationStyle.fireworks,
              onTap: () => onStyleTap(CelebrationStyle.fireworks),
            ),
            _AnimationChip(
              label: 'School Pride',
              icon: Icons.flag_rounded,
              isSelected: selectedStyle == CelebrationStyle.schoolPride,
              onTap: () => onStyleTap(CelebrationStyle.schoolPride),
            ),
          ],
        ),
      ],
    );
  }
}

class _AnimationChip extends StatelessWidget {
  const _AnimationChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor:
            isSelected ? const Color(0xFF0F172A) : const Color(0xFF475467),
        backgroundColor:
            isSelected ? const Color(0xFFEAFBF1) : const Color(0xFFFFFFFF),
        side: BorderSide(
          color: isSelected ? const Color(0xFF16A34A) : const Color(0xFFD0D5DD),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ShimmerBlock extends StatefulWidget {
  const _ShimmerBlock({
    required this.width,
    required this.height,
    required this.borderRadius,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  State<_ShimmerBlock> createState() => _ShimmerBlockState();
}

class _ShimmerBlockState extends State<_ShimmerBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        final double shift = lerpDouble(-1.6, 1.6, _controller.value)!;
        return ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: Container(
            width: widget.width,
            height: widget.height,
            color: const Color(0xFFECEFF3),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(shift - 1, 0),
                  end: Alignment(shift + 1, 0),
                  colors: const <Color>[
                    Color(0xFFECEFF3),
                    Color(0xFFF8FAFC),
                    Color(0xFFECEFF3),
                  ],
                  stops: const <double>[0.1, 0.45, 0.9],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
