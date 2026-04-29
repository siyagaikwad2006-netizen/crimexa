import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crimexa/models/models.dart';
import 'package:crimexa/services/firebase/firestore_service.dart';
import 'package:crimexa/services/ai/ai_service.dart';

// ─── Core Service Providers ───────────────────────────────────────────────────

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService(ref.watch(firestoreProvider));
});

final aiServiceProvider = Provider<AIService>((ref) {
  return AIService();
});

// ─── Auth Providers ───────────────────────────────────────────────────────────

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authState = ref.watch(authStateProvider);
  final user = authState.value;
  if (user == null) return null;
  final service = ref.watch(firestoreServiceProvider);
  return service.getUser(user.uid);
});

// ─── Dashboard Provider ───────────────────────────────────────────────────────

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null) return DashboardStats.mock;
  final service = ref.watch(firestoreServiceProvider);
  return service.getDashboardStats(user.uid);
});

// ─── Cases Providers ──────────────────────────────────────────────────────────

final casesListProvider = StreamProvider<List<CaseModel>>((ref) {
  final authState = ref.watch(authStateProvider);
  final userId = authState.value?.uid;
  if (userId == null) return const Stream.empty();
  final service = ref.watch(firestoreServiceProvider);
  return service.watchCases(userId);
});

final caseDetailProvider = StreamProvider.family<CaseModel?, String>((ref, caseId) {
  final service = ref.watch(firestoreServiceProvider);
  return service.watchCase(caseId);
});

// ─── Case State Notifier ──────────────────────────────────────────────────────

class CaseStateNotifier extends StateNotifier<AsyncValue<CaseModel?>> {
  final FirestoreService _service;
  final String? _officerId;
  final String? _officerName;

  CaseStateNotifier(this._service, this._officerId, this._officerName)
      : super(const AsyncValue.data(null));

  Future<String> createNewCase() async {
    state = const AsyncValue.loading();
    try {
      final caseId = await _service.createCase(
        officerId: _officerId ?? '',
        officerName: _officerName ?? 'Unknown Officer',
      );
      state = AsyncValue.data(await _service.getCase(caseId));
      return caseId;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateCrimeDetails({
    required String caseId,
    required CrimeType crimeType,
    required String description,
    required String location,
    required CasePriority priority,
    required SceneType sceneType,
    required TimeOfDay timeOfDay,
    required String sceneNotes,
    required DateTime incidentDate,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _service.updateCaseDetails(
        caseId: caseId,
        crimeType: crimeType,
        description: description,
        location: location,
        priority: priority,
        sceneType: sceneType,
        timeOfDay: timeOfDay,
        sceneNotes: sceneNotes,
        incidentDate: incidentDate,
      );
      state = AsyncValue.data(await _service.getCase(caseId));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> saveAIResult(String caseId, AIResult result) async {
    await _service.saveAIResult(caseId, result);
    state = AsyncValue.data(await _service.getCase(caseId));
  }

  Future<void> saveReconstruction(String caseId, ReconstructionData data) async {
    await _service.saveReconstruction(caseId, data);
    state = AsyncValue.data(await _service.getCase(caseId));
  }
}

final caseStateProvider = StateNotifierProvider<CaseStateNotifier, AsyncValue<CaseModel?>>((ref) {
  final service = ref.watch(firestoreServiceProvider);
  final user = ref.watch(authStateProvider).value;
  final userModel = ref.watch(currentUserProvider).value;
  return CaseStateNotifier(service, user?.uid, userModel?.name);
});

// ─── AI Analysis Provider ─────────────────────────────────────────────────────

class AIAnalysisNotifier extends StateNotifier<AsyncValue<AIResult?>> {
  final AIService _aiService;

  AIAnalysisNotifier(this._aiService) : super(const AsyncValue.data(null));

  Future<AIResult?> analyze(String caseId) async {
    state = const AsyncValue.loading();
    try {
      final result = await _aiService.analyzeCase(caseId);
      state = AsyncValue.data(result);
      return result;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  void reset() => state = const AsyncValue.data(null);
}

final aiAnalysisProvider = StateNotifierProvider<AIAnalysisNotifier, AsyncValue<AIResult?>>((ref) {
  return AIAnalysisNotifier(ref.watch(aiServiceProvider));
});

// ─── Upload Providers ─────────────────────────────────────────────────────────

class UploadState {
  final List<String> uploadedImagePaths;
  final bool isUploading;
  final double uploadProgress;
  final String? error;

  const UploadState({
    this.uploadedImagePaths = const [],
    this.isUploading = false,
    this.uploadProgress = 0,
    this.error,
  });

  UploadState copyWith({
    List<String>? uploadedImagePaths,
    bool? isUploading,
    double? uploadProgress,
    String? error,
  }) =>
      UploadState(
        uploadedImagePaths: uploadedImagePaths ?? this.uploadedImagePaths,
        isUploading: isUploading ?? this.isUploading,
        uploadProgress: uploadProgress ?? this.uploadProgress,
        error: error ?? this.error,
      );
}

class UploadNotifier extends StateNotifier<UploadState> {
  UploadNotifier() : super(const UploadState());

  void addImage(String path) {
    state = state.copyWith(
      uploadedImagePaths: [...state.uploadedImagePaths, path],
    );
  }

  void removeImage(int index) {
    final updated = List<String>.from(state.uploadedImagePaths)
      ..removeAt(index);
    state = state.copyWith(uploadedImagePaths: updated);
  }

  void setProgress(double progress) {
    state = state.copyWith(uploadProgress: progress);
  }

  void setUploading(bool uploading) {
    state = state.copyWith(isUploading: uploading);
  }

  void setError(String? error) {
    state = state.copyWith(error: error);
  }

  void reset() {
    state = const UploadState();
  }
}

final sceneUploadProvider = StateNotifierProvider<UploadNotifier, UploadState>((ref) {
  return UploadNotifier();
});

final evidenceUploadProvider = StateNotifierProvider<UploadNotifier, UploadState>((ref) {
  return UploadNotifier();
});

// ─── Evidence List Provider ───────────────────────────────────────────────────

class EvidenceNotifier extends StateNotifier<List<EvidenceModel>> {
  EvidenceNotifier() : super([]);

  void add(EvidenceModel e) => state = [...state, e];
  void remove(String id) => state = state.where((e) => e.id != id).toList();
  void clear() => state = [];
}

final evidenceListProvider = StateNotifierProvider<EvidenceNotifier, List<EvidenceModel>>((ref) {
  return EvidenceNotifier();
});

// ─── Reconstruction Provider ──────────────────────────────────────────────────

class ReconstructionNotifier extends StateNotifier<AsyncValue<ReconstructionData?>> {
  final AIService _aiService;

  ReconstructionNotifier(this._aiService) : super(const AsyncValue.data(null));

  Future<ReconstructionData?> generate(String caseId) async {
    state = const AsyncValue.loading();
    try {
      final data = await _aiService.generateReconstruction(caseId);
      state = AsyncValue.data(data);
      return data;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final reconstructionProvider = StateNotifierProvider<ReconstructionNotifier, AsyncValue<ReconstructionData?>>((ref) {
  return ReconstructionNotifier(ref.watch(aiServiceProvider));
});

// ─── Playback Provider ────────────────────────────────────────────────────────

class PlaybackState {
  final bool isPlaying;
  final double progress;
  final int currentEventIndex;
  final String currentCameraView;

  const PlaybackState({
    this.isPlaying = false,
    this.progress = 0,
    this.currentEventIndex = 0,
    this.currentCameraView = 'CAM-A · 3D VIEW',
  });

  PlaybackState copyWith({
    bool? isPlaying,
    double? progress,
    int? currentEventIndex,
    String? currentCameraView,
  }) =>
      PlaybackState(
        isPlaying: isPlaying ?? this.isPlaying,
        progress: progress ?? this.progress,
        currentEventIndex: currentEventIndex ?? this.currentEventIndex,
        currentCameraView: currentCameraView ?? this.currentCameraView,
      );
}

class PlaybackNotifier extends StateNotifier<PlaybackState> {
  PlaybackNotifier() : super(const PlaybackState());

  void togglePlay() => state = state.copyWith(isPlaying: !state.isPlaying);
  void pause() => state = state.copyWith(isPlaying: false);
  void play() => state = state.copyWith(isPlaying: true);
  void setProgress(double p) => state = state.copyWith(progress: p.clamp(0.0, 1.0));
  void setEventIndex(int i) => state = state.copyWith(currentEventIndex: i);
  void setCameraView(String v) => state = state.copyWith(currentCameraView: v);

  void reset() {
    state = state.copyWith(
      isPlaying: false,
      progress: 0,
      currentEventIndex: 0,
    );
  }
}

final playbackProvider = StateNotifierProvider<PlaybackNotifier, PlaybackState>((ref) {
  return PlaybackNotifier();
});

// ─── Report Provider ──────────────────────────────────────────────────────────

class ReportNotifier extends StateNotifier<AsyncValue<String?>> {
  ReportNotifier() : super(const AsyncValue.data(null));

  Future<String?> generate(String caseId) async {
    state = const AsyncValue.loading();
    try {
      await Future.delayed(const Duration(seconds: 2));
      const pdfUrl = 'https://firebasestorage.example.com/report.pdf';
      state = const AsyncValue.data(pdfUrl);
      return pdfUrl;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }
}

final reportProvider = StateNotifierProvider<ReportNotifier, AsyncValue<String?>>((ref) {
  return ReportNotifier();
});
