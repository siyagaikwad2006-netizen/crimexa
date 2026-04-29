import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:crimexa/core/theme/app_theme.dart';
import 'package:crimexa/core/constants/app_constants.dart';
import 'package:crimexa/models/models.dart';
import 'package:crimexa/providers/providers.dart';
import 'package:crimexa/widgets/common/common_widgets.dart';

class ReconstructionScreen extends ConsumerStatefulWidget {
  final String caseId;
  const ReconstructionScreen({super.key, required this.caseId});

  @override
  ConsumerState<ReconstructionScreen> createState() =>
      _ReconstructionScreenState();
}

class _ReconstructionScreenState extends ConsumerState<ReconstructionScreen>
    with TickerProviderStateMixin {
  // Playback
  Timer? _playbackTimer;
  double _progress = 0.0;
  bool _isPlaying = false;
  int _currentEventIndex = 0;
  String _currentCamera = 'CAM-A · 3D VIEW';
  bool _isLoading = true;

  // Scene animation controllers
  late AnimationController _suspectController;
  late AnimationController _scanController;
  late AnimationController _bloodController;
  late AnimationController _pulseController;

  late Animation<double> _suspectX;
  late Animation<double> _bloodOpacity;

  static const _totalDurationSeconds = 225; // 3:45

  final List<TimelineEvent> _events = [
    TimelineEvent(
      index: 0, eventId: 'enter', label: 'Suspect enters through door',
      timestampSeconds: 12, isKeyEvent: true,
    ),
    TimelineEvent(
      index: 1, eventId: 'confront', label: 'Confrontation begins',
      timestampSeconds: 45,
    ),
    TimelineEvent(
      index: 2, eventId: 'attack', label: 'Knife attack — victim falls',
      timestampSeconds: 92, isKeyEvent: true,
    ),
    TimelineEvent(
      index: 3, eventId: 'drop', label: 'Weapon dropped at scene',
      timestampSeconds: 118,
    ),
    TimelineEvent(
      index: 4, eventId: 'flee', label: 'Suspect flees the scene',
      timestampSeconds: 150, isKeyEvent: true,
    ),
  ];

  final List<String> _cameras = [
    'CAM-A · 3D VIEW',
    'CAM-B · TOP VIEW',
    'CAM-C · ENTRY POINT',
    'CAM-D · EVIDENCE ZONE',
  ];

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadScene();
  }

  void _initAnimations() {
    _suspectController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _bloodController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _suspectX = Tween<double>(begin: 0.18, end: 0.42).animate(
      CurvedAnimation(parent: _suspectController, curve: Curves.easeInOut),
    );

    _bloodOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _bloodController, curve: Curves.easeIn),
    );
  }

  Future<void> _loadScene() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _isLoading = false);
  }

  void _togglePlay() {
    setState(() => _isPlaying = !_isPlaying);
    if (_isPlaying) {
      _playbackTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
        if (!mounted) { _playbackTimer?.cancel(); return; }
        setState(() {
          _progress += 0.1 / _totalDurationSeconds;
          if (_progress >= 1.0) {
            _progress = 1.0;
            _isPlaying = false;
            _playbackTimer?.cancel();
            return;
          }
          final currentSec = (_progress * _totalDurationSeconds).toInt();
          _updateEventIndex(currentSec);
          if (currentSec > 92 && _bloodController.value == 0) {
            _bloodController.forward();
          }
        });
      });
    } else {
      _playbackTimer?.cancel();
    }
  }

  void _updateEventIndex(int seconds) {
    for (int i = _events.length - 1; i >= 0; i--) {
      if (seconds >= _events[i].timestampSeconds) {
        if (_currentEventIndex != i) {
          setState(() => _currentEventIndex = i);
        }
        break;
      }
    }
  }

  void _seekTo(double value) {
    setState(() {
      _progress = value.clamp(0.0, 1.0);
      final sec = (_progress * _totalDurationSeconds).toInt();
      _updateEventIndex(sec);
    });
  }

  void _replay() {
    _playbackTimer?.cancel();
    _bloodController.reset();
    setState(() {
      _progress = 0;
      _currentEventIndex = 0;
      _isPlaying = false;
    });
  }

  void _jumpToEvent(int index) {
    final event = _events[index];
    _seekTo(event.timestampSeconds / _totalDurationSeconds);
    if (!_isPlaying) _togglePlay();
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    _suspectController.dispose();
    _scanController.dispose();
    _bloodController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: CrimexaAppBar(
              subtitle: '3D SCENE ENGINE',
              title: 'Crime Reconstruction',
              onBack: () => context.pop(),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _CameraMenuButton(
                    cameras: _cameras,
                    current: _currentCamera,
                    onSelect: (cam) => setState(() => _currentCamera = cam),
                  ),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(child: _buildLegend()),
          SliverToBoxAdapter(child: _buildViewport()),
          SliverToBoxAdapter(child: _buildPlaybackControls()),
          SliverToBoxAdapter(child: _buildTimeline()),
          SliverToBoxAdapter(child: _buildEventTimeline()),
          SliverToBoxAdapter(child: _buildEvidenceHotspots()),
          SliverToBoxAdapter(child: _buildActionButtons()),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: Row(
        children: [
          _LegendDot(color: AppColors.dangerLight, label: 'Suspect'),
          const SizedBox(width: 16),
          _LegendDot(color: AppColors.accentLight, label: 'Victim'),
          const SizedBox(width: 16),
          _LegendDot(color: AppColors.dangerLight.withOpacity(0.6), label: 'Blood'),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              'CASE-${widget.caseId.substring(0, 4).toUpperCase()}',
              style: AppTextStyles.caseId,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewport() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 300,
          decoration: BoxDecoration(
            color: const Color(0xFF0A0F1A),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderHighlight),
          ),
          child: _isLoading
              ? _buildLoadingViewport()
              : Stack(
                  children: [
                    _buildSceneBackground(),
                    _buildSceneContent(),
                    _buildScanLine(),
                    _buildViewportOverlay(),
                  ],
                ),
        ),
      ).animate().fadeIn(duration: 500.ms),
    );
  }

  Widget _buildLoadingViewport() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              color: AppColors.accent,
              strokeWidth: 2,
              value: null,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'LOADING 3D SCENE...',
            style: AppTextStyles.monoAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildSceneBackground() {
    return CustomPaint(
      painter: _ScenePainter(),
      size: const Size(double.infinity, 300),
    );
  }

  Widget _buildSceneContent() {
    return AnimatedBuilder(
      animation: Listenable.merge([_suspectController, _bloodController]),
      builder: (context, _) {
        return CustomPaint(
          painter: _AnimatedScenePainter(
            suspectX: _suspectX.value,
            bloodOpacity: _bloodOpacity.value,
            progress: _progress,
          ),
          size: const Size(double.infinity, 300),
        );
      },
    );
  }

  Widget _buildScanLine() {
    return AnimatedBuilder(
      animation: _scanController,
      builder: (_, __) => Positioned(
        top: _scanController.value * 300,
        left: 0, right: 0,
        child: Container(
          height: 2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                AppColors.accent.withOpacity(0.6),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildViewportOverlay() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _OverlayTag(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (_, __) => Container(
                        width: 6, height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.danger.withOpacity(
                            0.5 + _pulseController.value * 0.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text('LIVE REC',
                        style: TextStyle(
                          fontFamily: 'ShareTechMono',
                          fontSize: 10,
                          color: AppColors.dangerLight,
                        )),
                  ],
                ),
                borderColor: AppColors.danger.withOpacity(0.4),
              ),
              _OverlayTag(
                child: Text(
                  _currentCamera,
                  style: const TextStyle(
                    fontFamily: 'ShareTechMono',
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
                borderColor: AppColors.border,
              ),
            ],
          ),
          const Spacer(),
          // Progress overlay
          Row(
            children: [
              _OverlayTag(
                child: Text(
                  _formatTime((_progress * _totalDurationSeconds).toInt()),
                  style: const TextStyle(
                    fontFamily: 'ShareTechMono',
                    fontSize: 10,
                    color: AppColors.accentLight,
                  ),
                ),
                borderColor: AppColors.border,
              ),
              const SizedBox(width: 8),
              if (_currentEventIndex < _events.length)
                Expanded(
                  child: _OverlayTag(
                    child: Text(
                      _events[_currentEventIndex].label,
                      style: const TextStyle(
                        fontFamily: 'ShareTechMono',
                        fontSize: 9,
                        color: AppColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    borderColor: AppColors.border,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _ControlBtn(
            icon: Icons.skip_previous_rounded,
            onTap: () { _seekTo(0); },
            size: 20,
          ),
          const SizedBox(width: 12),
          _ControlBtn(
            icon: Icons.replay_5_rounded,
            onTap: () { _seekTo(_progress - 5 / _totalDurationSeconds); },
            size: 20,
          ),
          const SizedBox(width: 14),
          // Main play/pause button
          GestureDetector(
            onTap: _togglePlay,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: AppColors.accentGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
          ).animate().scale(duration: 300.ms),
          const SizedBox(width: 14),
          _ControlBtn(
            icon: Icons.forward_5_rounded,
            onTap: () { _seekTo(_progress + 5 / _totalDurationSeconds); },
            size: 20,
          ),
          const SizedBox(width: 12),
          _ControlBtn(
            icon: Icons.replay_rounded,
            onTap: _replay,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    final currentSec = (_progress * _totalDurationSeconds).toInt();

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatTime(currentSec),
                style: AppTextStyles.monoAccent,
              ),
              Text(
                _formatTime(_totalDurationSeconds),
                style: AppTextStyles.monoSmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onHorizontalDragUpdate: (details) {
              final box = context.findRenderObject() as RenderBox;
              final pos = details.localPosition.dx / (box.size.width - 48);
              _seekTo(pos);
            },
            onTapDown: (details) {
              final box = context.findRenderObject() as RenderBox;
              final pos = details.localPosition.dx / (box.size.width - 48);
              _seekTo(pos);
            },
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                // Track
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                // Filled
                FractionallySizedBox(
                  widthFactor: _progress.clamp(0.0, 1.0),
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.accent, AppColors.accentLight],
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                // Event markers on timeline
                ..._events.map((e) {
                  final pos = e.timestampSeconds / _totalDurationSeconds;
                  return Positioned(
                    left: pos * (MediaQuery.of(context).size.width - 48) - 4,
                    child: Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        color: e.isKeyEvent
                            ? AppColors.danger
                            : AppColors.accentLight,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.background, width: 1.5,
                        ),
                      ),
                    ),
                  );
                }),
                // Thumb
                Positioned(
                  left: (_progress.clamp(0.0, 1.0) *
                          (MediaQuery.of(context).size.width - 48)) - 8,
                  child: Container(
                    width: 16, height: 16,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withOpacity(0.5),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventTimeline() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('EVENT TIMELINE', style: AppTextStyles.sectionLabel),
          const SizedBox(height: 12),
          ...(_events.asMap().entries.map((entry) {
            final i = entry.key;
            final event = entry.value;
            final isDone = i < _currentEventIndex;
            final isActive = i == _currentEventIndex;
            final isFuture = i > _currentEventIndex;

            return GestureDetector(
              onTap: () => _jumpToEvent(i),
              child: Container(
                margin: const EdgeInsets.only(bottom: 2),
                padding: const EdgeInsets.symmetric(
                    horizontal: 0, vertical: 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withOpacity(0.05),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    // Step indicator
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone
                            ? AppColors.success.withOpacity(0.2)
                            : isActive
                                ? AppColors.accent.withOpacity(0.3)
                                : Colors.white.withOpacity(0.05),
                        border: Border.all(
                          color: isDone
                              ? AppColors.success
                              : isActive
                                  ? AppColors.accent
                                  : AppColors.border,
                          width: isActive ? 1.5 : 1,
                        ),
                      ),
                      child: Center(
                        child: isDone
                            ? const Icon(Icons.check, size: 14,
                                color: AppColors.successLight)
                            : isActive
                                ? const Icon(Icons.play_arrow_rounded,
                                    size: 14,
                                    color: AppColors.accentLight)
                                : Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        event.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isActive
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isDone
                              ? AppColors.textSecondary
                              : isActive
                                  ? AppColors.accentLight
                                  : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      event.formattedTime,
                      style: AppTextStyles.monoSmall,
                    ),
                    const SizedBox(width: 8),
                    if (event.isKeyEvent)
                      Container(
                        width: 6, height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.danger,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ).animate(delay: Duration(milliseconds: i * 60)).fadeIn(),
            );
          })),
        ],
      ),
    );
  }

  Widget _buildEvidenceHotspots() {
    final hotspots = [
      ('🩸', 'Blood Pool', 'B1', AppColors.danger),
      ('🔪', 'Knife', 'W1', AppColors.warning),
      ('👣', 'Footprint', 'F1', AppColors.accentLight),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('EVIDENCE HOTSPOTS', style: AppTextStyles.sectionLabel),
          const SizedBox(height: 12),
          Row(
            children: hotspots.map((h) {
              final (icon, label, tag, color) = h;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(icon, style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                    color: color.withOpacity(0.5)),
                              ),
                              child: Text(
                                tag,
                                style: TextStyle(
                                  fontFamily: 'ShareTechMono',
                                  fontSize: 9,
                                  color: color,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        children: [
          PrimaryButton(
            label: '📋  Generate Final Report',
            onPressed: () =>
                context.push('/cases/${widget.caseId}/report'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.share_rounded, size: 16),
                  label: const Text('Share'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.download_rounded, size: 16),
                  label: const Text('Export'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

// ─── Scene Painters ───────────────────────────────────────────────────────────

class _ScenePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = const Color(0xFF0A0F1A);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Grid lines
    final gridPaint = Paint()
      ..color = AppColors.accent.withOpacity(0.07)
      ..strokeWidth = 0.5;
    for (double x = 0; x < size.width; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Floor plane
    final floorPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, AppColors.accent.withOpacity(0.06)],
      ).createShader(Rect.fromLTWH(0, size.height * 0.7, size.width, size.height * 0.3));
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.7, size.width, size.height * 0.3),
      floorPaint,
    );
    // Floor line
    final floorLinePaint = Paint()
      ..color = AppColors.accent.withOpacity(0.2)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height * 0.7),
      Offset(size.width, size.height * 0.7),
      floorLinePaint,
    );

    // Room walls
    final wallPaint = Paint()
      ..color = AppColors.accent.withOpacity(0.15)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final roomRect = Rect.fromLTWH(
      size.width * 0.05, size.height * 0.05,
      size.width * 0.9, size.height * 0.65,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(roomRect, const Radius.circular(4)),
      wallPaint,
    );

    // Door
    final doorPaint = Paint()
      ..color = AppColors.accent.withOpacity(0.12)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.07, size.height * 0.1,
        size.width * 0.1, size.height * 0.5,
      ),
      doorPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.07, size.height * 0.1,
        size.width * 0.1, size.height * 0.5,
      ),
      wallPaint,
    );

    // Window
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.75, size.height * 0.08,
        size.width * 0.18, size.height * 0.2,
      ),
      doorPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.75, size.height * 0.08,
        size.width * 0.18, size.height * 0.2,
      ),
      wallPaint,
    );

    // Table
    final tablePaint = Paint()
      ..color = AppColors.accent.withOpacity(0.1)
      ..style = PaintingStyle.fill;
    final tableRect = Rect.fromLTWH(
      size.width * 0.35, size.height * 0.45,
      size.width * 0.3, size.height * 0.18,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(tableRect, const Radius.circular(6)),
      tablePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(tableRect, const Radius.circular(6)),
      wallPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _AnimatedScenePainter extends CustomPainter {
  final double suspectX;
  final double bloodOpacity;
  final double progress;

  _AnimatedScenePainter({
    required this.suspectX,
    required this.bloodOpacity,
    required this.progress,
  });

  void _drawFigure(Canvas canvas, Offset center, Color color, bool fallen) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (!fallen) {
      // Standing figure
      canvas.drawCircle(Offset(center.dx, center.dy - 22), 9, paint);
      canvas.drawLine(Offset(center.dx, center.dy - 13),
          Offset(center.dx, center.dy + 15), paint);
      canvas.drawLine(Offset(center.dx, center.dy - 4),
          Offset(center.dx - 14, center.dy + 6), paint);
      canvas.drawLine(Offset(center.dx, center.dy - 4),
          Offset(center.dx + 14, center.dy + 6), paint);
      canvas.drawLine(Offset(center.dx, center.dy + 15),
          Offset(center.dx - 10, center.dy + 28), paint);
      canvas.drawLine(Offset(center.dx, center.dy + 15),
          Offset(center.dx + 10, center.dy + 28), paint);
    } else {
      // Fallen figure
      canvas.drawCircle(Offset(center.dx + 16, center.dy - 6), 8, paint);
      canvas.drawLine(Offset(center.dx + 8, center.dy - 6),
          Offset(center.dx - 18, center.dy - 2), paint);
      canvas.drawLine(Offset(center.dx - 4, center.dy - 4),
          Offset(center.dx - 8, center.dy - 16), paint);
      canvas.drawLine(Offset(center.dx - 4, center.dy - 4),
          Offset(center.dx - 6, center.dy + 8), paint);
      canvas.drawLine(Offset(center.dx - 18, center.dy - 2),
          Offset(center.dx - 28, center.dy - 12), paint);
      canvas.drawLine(Offset(center.dx - 18, center.dy - 2),
          Offset(center.dx - 24, center.dy + 10), paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Suspect
    if (progress < 0.67) {
      final sx = size.width * suspectX;
      final sy = size.height * 0.55;
      _drawFigure(canvas, Offset(sx, sy), AppColors.dangerLight, false);

      // Suspect label
      final textPainter = TextPainter(
        text: TextSpan(
          text: 'SUSPECT',
          style: TextStyle(
            fontFamily: 'ShareTechMono',
            fontSize: 8,
            color: AppColors.dangerLight.withOpacity(0.8),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset(sx + 12, sy - 32));
    }

    // Victim (fallen after event 2)
    final victimX = size.width * 0.72;
    final victimY = size.height * 0.72;
    _drawFigure(
      canvas,
      Offset(victimX, victimY),
      AppColors.accentLight,
      progress > 0.41,
    );

    // Victim label
    final victimLabel = TextPainter(
      text: TextSpan(
        text: 'VICTIM',
        style: TextStyle(
          fontFamily: 'ShareTechMono',
          fontSize: 8,
          color: AppColors.accentLight.withOpacity(0.8),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    victimLabel.paint(canvas, Offset(victimX + 14, victimY - 18));

    // Blood pool
    if (bloodOpacity > 0) {
      final bloodPaint = Paint()
        ..color = AppColors.danger.withOpacity(bloodOpacity * 0.5)
        ..style = PaintingStyle.fill;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(victimX - 10, victimY + 18),
          width: 50 * bloodOpacity,
          height: 30 * bloodOpacity,
        ),
        bloodPaint,
      );

      // B1 marker
      if (bloodOpacity > 0.5) {
        final markerPaint = Paint()
          ..color = AppColors.danger.withOpacity(0.7)
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke;
        canvas.drawCircle(
          Offset(victimX - 10, victimY + 18),
          20,
          markerPaint,
        );
        final markerText = TextPainter(
          text: const TextSpan(
            text: 'B1',
            style: TextStyle(
              fontFamily: 'ShareTechMono',
              fontSize: 9,
              color: AppColors.dangerLight,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        markerText.paint(
            canvas, Offset(victimX - 16, victimY + 12));
      }
    }

    // Knife
    if (progress > 0.52) {
      final knifePaint = Paint()
        ..color = AppColors.textSecondary
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(victimX - 30, victimY + 5),
        Offset(victimX - 52, victimY - 14),
        knifePaint,
      );

      // W1 marker
      final wMarkerPaint = Paint()
        ..color = AppColors.warning.withOpacity(0.6)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(
        Offset(victimX - 40, victimY - 4),
        14,
        wMarkerPaint,
      );
      final wText = TextPainter(
        text: const TextSpan(
          text: 'W1',
          style: TextStyle(
            fontFamily: 'ShareTechMono',
            fontSize: 9,
            color: AppColors.warningLight,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      wText.paint(canvas, Offset(victimX - 47, victimY - 10));
    }

    // Motion path
    if (progress > 0.05 && progress < 0.67) {
      final pathPaint = Paint()
        ..color = AppColors.dangerLight.withOpacity(0.25)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final path = Path()
        ..moveTo(size.width * 0.15, size.height * 0.55)
        ..quadraticBezierTo(
          size.width * 0.45, size.height * 0.58,
          victimX - 60, victimY - 20,
        );

      final dashPath = _createDashedPath(path, 6, 4);
      canvas.drawPath(dashPath, pathPaint);
    }
  }

  Path _createDashedPath(Path source, double dashLen, double gapLen) {
    final result = Path();
    final metrics = source.computeMetrics();
    for (final metric in metrics) {
      double distance = 0;
      bool draw = true;
      while (distance < metric.length) {
        final len = draw ? dashLen : gapLen;
        if (draw) {
          result.addPath(
            metric.extractPath(distance, distance + len),
            Offset.zero,
          );
        }
        distance += len;
        draw = !draw;
      }
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant _AnimatedScenePainter old) =>
      old.suspectX != suspectX ||
      old.bloodOpacity != bloodOpacity ||
      old.progress != progress;
}

// ─── Helper Widgets ───────────────────────────────────────────────────────────

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: color, blurRadius: 4)],
          ),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            )),
      ],
    );
  }
}

class _OverlayTag extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  const _OverlayTag({required this.child, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.65),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}

class _ControlBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  const _ControlBtn({
    required this.icon,
    required this.onTap,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: size, color: AppColors.textPrimary),
      ),
    );
  }
}

class _CameraMenuButton extends StatelessWidget {
  final List<String> cameras;
  final String current;
  final void Function(String) onSelect;

  const _CameraMenuButton({
    required this.cameras,
    required this.current,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onSelect,
      color: AppColors.surfaceElevated,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      itemBuilder: (_) => cameras
          .map((c) => PopupMenuItem(
                value: c,
                child: Row(
                  children: [
                    Icon(
                      Icons.videocam_rounded,
                      size: 16,
                      color: c == current
                          ? AppColors.accent
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      c,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'ShareTechMono',
                        color: c == current
                            ? AppColors.accentLight
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ))
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.videocam_rounded,
                size: 16, color: AppColors.accentLight),
            const SizedBox(width: 6),
            const Text(
              'Camera',
              style: TextStyle(
                  fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more_rounded,
                size: 14, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
