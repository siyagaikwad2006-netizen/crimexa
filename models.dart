import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crimexa/core/constants/app_constants.dart';

// ─── User Model ───────────────────────────────────────────────────────────────

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String badgeId;
  final String department;
  final UserRole role;
  final String? avatarUrl;
  final int totalCases;
  final int solvedCases;
  final int yearsOfService;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.badgeId,
    required this.department,
    this.role = UserRole.officer,
    this.avatarUrl,
    this.totalCases = 0,
    this.solvedCases = 0,
    this.yearsOfService = 0,
    required this.createdAt,
    this.lastLoginAt,
  });

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name[0].toUpperCase();
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      badgeId: data['badgeId'] ?? '',
      department: data['department'] ?? '',
      role: UserRole.values.firstWhere(
        (r) => r.name == data['role'],
        orElse: () => UserRole.officer,
      ),
      avatarUrl: data['avatarUrl'],
      totalCases: data['totalCases'] ?? 0,
      solvedCases: data['solvedCases'] ?? 0,
      yearsOfService: data['yearsOfService'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastLoginAt: data['lastLoginAt'] != null
          ? (data['lastLoginAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'email': email,
    'badgeId': badgeId,
    'department': department,
    'role': role.name,
    'avatarUrl': avatarUrl,
    'totalCases': totalCases,
    'solvedCases': solvedCases,
    'yearsOfService': yearsOfService,
    'createdAt': Timestamp.fromDate(createdAt),
    'lastLoginAt': lastLoginAt != null ? Timestamp.fromDate(lastLoginAt!) : null,
  };

  UserModel copyWith({
    String? name,
    String? email,
    String? badgeId,
    String? department,
    UserRole? role,
    String? avatarUrl,
    int? totalCases,
    int? solvedCases,
    int? yearsOfService,
  }) => UserModel(
    uid: uid,
    name: name ?? this.name,
    email: email ?? this.email,
    badgeId: badgeId ?? this.badgeId,
    department: department ?? this.department,
    role: role ?? this.role,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    totalCases: totalCases ?? this.totalCases,
    solvedCases: solvedCases ?? this.solvedCases,
    yearsOfService: yearsOfService ?? this.yearsOfService,
    createdAt: createdAt,
    lastLoginAt: lastLoginAt,
  );
}

// ─── Scene Image Model ────────────────────────────────────────────────────────

class SceneImage {
  final String id;
  final String url;
  final String fileName;
  final int fileSizeBytes;
  final DateTime uploadedAt;

  const SceneImage({
    required this.id,
    required this.url,
    required this.fileName,
    required this.fileSizeBytes,
    required this.uploadedAt,
  });

  factory SceneImage.fromMap(Map<String, dynamic> map) => SceneImage(
    id: map['id'] ?? '',
    url: map['url'] ?? '',
    fileName: map['fileName'] ?? '',
    fileSizeBytes: map['fileSizeBytes'] ?? 0,
    uploadedAt: (map['uploadedAt'] as Timestamp).toDate(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'url': url,
    'fileName': fileName,
    'fileSizeBytes': fileSizeBytes,
    'uploadedAt': Timestamp.fromDate(uploadedAt),
  };
}

// ─── Evidence Model ───────────────────────────────────────────────────────────

class EvidenceModel {
  final String id;
  final String caseId;
  final EvidenceType type;
  final String notes;
  final String? imageUrl;
  final String? barcode;
  final DateTime collectedAt;
  final String collectedBy;
  final Map<String, dynamic> metadata;

  const EvidenceModel({
    required this.id,
    required this.caseId,
    required this.type,
    this.notes = '',
    this.imageUrl,
    this.barcode,
    required this.collectedAt,
    required this.collectedBy,
    this.metadata = const {},
  });

  factory EvidenceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EvidenceModel(
      id: doc.id,
      caseId: data['caseId'] ?? '',
      type: EvidenceType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => EvidenceType.other,
      ),
      notes: data['notes'] ?? '',
      imageUrl: data['imageUrl'],
      barcode: data['barcode'],
      collectedAt: (data['collectedAt'] as Timestamp).toDate(),
      collectedBy: data['collectedBy'] ?? '',
      metadata: Map<String, dynamic>.from(data['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'caseId': caseId,
    'type': type.name,
    'notes': notes,
    'imageUrl': imageUrl,
    'barcode': barcode,
    'collectedAt': Timestamp.fromDate(collectedAt),
    'collectedBy': collectedBy,
    'metadata': metadata,
  };
}

// ─── AI Result Model ──────────────────────────────────────────────────────────

class AIResult {
  final String caseId;
  final CrimeType predictedCrime;
  final double confidence;
  final ThreatLevel threatLevel;
  final int severityScore;
  final bool bloodDetected;
  final bool weaponDetected;
  final EvidenceType? detectedWeapon;
  final bool forcedEntry;
  final bool bodyDetected;
  final String recommendedAction;
  final List<String> keywords;
  final String emotionalTone;
  final int riskScore;
  final List<SimilarCase> similarCases;
  final Map<String, double> detectionConfidences;
  final DateTime analyzedAt;

  const AIResult({
    required this.caseId,
    required this.predictedCrime,
    required this.confidence,
    required this.threatLevel,
    required this.severityScore,
    this.bloodDetected = false,
    this.weaponDetected = false,
    this.detectedWeapon,
    this.forcedEntry = false,
    this.bodyDetected = false,
    required this.recommendedAction,
    this.keywords = const [],
    this.emotionalTone = '',
    this.riskScore = 0,
    this.similarCases = const [],
    this.detectionConfidences = const {},
    required this.analyzedAt,
  });

  factory AIResult.fromMap(Map<String, dynamic> map) => AIResult(
    caseId: map['caseId'] ?? '',
    predictedCrime: CrimeType.fromString(map['predictedCrime'] ?? 'unknown'),
    confidence: (map['confidence'] as num).toDouble(),
    threatLevel: ThreatLevel.fromString(map['threatLevel'] ?? 'medium'),
    severityScore: map['severityScore'] ?? 0,
    bloodDetected: map['bloodDetected'] ?? false,
    weaponDetected: map['weaponDetected'] ?? false,
    detectedWeapon: map['detectedWeapon'] != null
        ? EvidenceType.values.firstWhere(
            (e) => e.name == map['detectedWeapon'],
            orElse: () => EvidenceType.other,
          )
        : null,
    forcedEntry: map['forcedEntry'] ?? false,
    bodyDetected: map['bodyDetected'] ?? false,
    recommendedAction: map['recommendedAction'] ?? '',
    keywords: List<String>.from(map['keywords'] ?? []),
    emotionalTone: map['emotionalTone'] ?? '',
    riskScore: map['riskScore'] ?? 0,
    similarCases: (map['similarCases'] as List<dynamic>? ?? [])
        .map((e) => SimilarCase.fromMap(e as Map<String, dynamic>))
        .toList(),
    detectionConfidences: Map<String, double>.from(
      (map['detectionConfidences'] as Map? ?? {}).map(
        (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
      ),
    ),
    analyzedAt: map['analyzedAt'] is Timestamp
        ? (map['analyzedAt'] as Timestamp).toDate()
        : DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'caseId': caseId,
    'predictedCrime': predictedCrime.name,
    'confidence': confidence,
    'threatLevel': threatLevel.name,
    'severityScore': severityScore,
    'bloodDetected': bloodDetected,
    'weaponDetected': weaponDetected,
    'detectedWeapon': detectedWeapon?.name,
    'forcedEntry': forcedEntry,
    'bodyDetected': bodyDetected,
    'recommendedAction': recommendedAction,
    'keywords': keywords,
    'emotionalTone': emotionalTone,
    'riskScore': riskScore,
    'similarCases': similarCases.map((e) => e.toMap()).toList(),
    'detectionConfidences': detectionConfidences,
    'analyzedAt': Timestamp.fromDate(analyzedAt),
  };
}

class SimilarCase {
  final String caseId;
  final double matchPercentage;
  final CrimeType crimeType;
  final int year;

  const SimilarCase({
    required this.caseId,
    required this.matchPercentage,
    required this.crimeType,
    required this.year,
  });

  factory SimilarCase.fromMap(Map<String, dynamic> map) => SimilarCase(
    caseId: map['caseId'] ?? '',
    matchPercentage: (map['matchPercentage'] as num).toDouble(),
    crimeType: CrimeType.fromString(map['crimeType'] ?? 'unknown'),
    year: map['year'] ?? DateTime.now().year,
  );

  Map<String, dynamic> toMap() => {
    'caseId': caseId,
    'matchPercentage': matchPercentage,
    'crimeType': crimeType.name,
    'year': year,
  };
}

// ─── Reconstruction Model ─────────────────────────────────────────────────────

class ReconstructionData {
  final String caseId;
  final ReconstructionTemplate template;
  final List<TimelineEvent> animationTimeline;
  final String? unityAssetBundleUrl;
  final int totalDurationSeconds;
  final DateTime generatedAt;

  const ReconstructionData({
    required this.caseId,
    required this.template,
    required this.animationTimeline,
    this.unityAssetBundleUrl,
    required this.totalDurationSeconds,
    required this.generatedAt,
  });

  factory ReconstructionData.fromMap(Map<String, dynamic> map) =>
      ReconstructionData(
        caseId: map['caseId'] ?? '',
        template: ReconstructionTemplate.values.firstWhere(
          (t) => t.templateId == map['sceneType'],
          orElse: () => ReconstructionTemplate.generic,
        ),
        animationTimeline: (map['animationTimeline'] as List<dynamic>? ?? [])
            .map((e) => TimelineEvent.fromMap(e as Map<String, dynamic>))
            .toList(),
        unityAssetBundleUrl: map['unityAssetBundle'],
        totalDurationSeconds: map['totalDurationSeconds'] ?? 225,
        generatedAt: map['generatedAt'] is Timestamp
            ? (map['generatedAt'] as Timestamp).toDate()
            : DateTime.now(),
      );
}

class TimelineEvent {
  final int index;
  final String eventId;
  final String label;
  final int timestampSeconds;
  final String description;
  final bool isKeyEvent;

  const TimelineEvent({
    required this.index,
    required this.eventId,
    required this.label,
    required this.timestampSeconds,
    this.description = '',
    this.isKeyEvent = false,
  });

  factory TimelineEvent.fromMap(Map<String, dynamic> map) => TimelineEvent(
    index: map['index'] ?? 0,
    eventId: map['eventId'] ?? '',
    label: map['label'] ?? '',
    timestampSeconds: map['timestampSeconds'] ?? 0,
    description: map['description'] ?? '',
    isKeyEvent: map['isKeyEvent'] ?? false,
  );

  Map<String, dynamic> toMap() => {
    'index': index,
    'eventId': eventId,
    'label': label,
    'timestampSeconds': timestampSeconds,
    'description': description,
    'isKeyEvent': isKeyEvent,
  };

  String get formattedTime {
    final m = (timestampSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (timestampSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

// ─── Case Model ───────────────────────────────────────────────────────────────

class CaseModel {
  final String caseId;
  final String officerId;
  final String officerName;
  final CrimeType crimeType;
  final String description;
  final String location;
  final CasePriority priority;
  final CaseStatus status;
  final SceneType sceneType;
  final TimeOfDay timeOfDay;
  final String sceneNotes;
  final DateTime incidentDate;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<SceneImage> sceneImages;
  final List<EvidenceModel> evidence;
  final AIResult? aiResult;
  final ReconstructionData? reconstruction;

  const CaseModel({
    required this.caseId,
    required this.officerId,
    required this.officerName,
    required this.crimeType,
    required this.description,
    required this.location,
    this.priority = CasePriority.medium,
    this.status = CaseStatus.open,
    this.sceneType = SceneType.indoor,
    this.timeOfDay = TimeOfDay.day,
    this.sceneNotes = '',
    required this.incidentDate,
    required this.createdAt,
    this.updatedAt,
    this.sceneImages = const [],
    this.evidence = const [],
    this.aiResult,
    this.reconstruction,
  });

  String get formattedCaseId {
    return 'CASE-${createdAt.year}-${caseId.substring(0, 4).toUpperCase()}';
  }

  bool get hasAIResult => aiResult != null;
  bool get hasReconstruction => reconstruction != null;
  int get sceneImageCount => sceneImages.length;
  int get evidenceCount => evidence.length;

  factory CaseModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CaseModel(
      caseId: doc.id,
      officerId: data['officerId'] ?? '',
      officerName: data['officerName'] ?? '',
      crimeType: CrimeType.fromString(data['crimeType'] ?? 'unknown'),
      description: data['description'] ?? '',
      location: data['location'] ?? '',
      priority: CasePriority.fromString(data['priority'] ?? 'medium'),
      status: CaseStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => CaseStatus.open,
      ),
      sceneType: SceneType.values.firstWhere(
        (s) => s.name == data['sceneType'],
        orElse: () => SceneType.indoor,
      ),
      timeOfDay: TimeOfDay.values.firstWhere(
        (t) => t.name == data['timeOfDay'],
        orElse: () => TimeOfDay.day,
      ),
      sceneNotes: data['sceneNotes'] ?? '',
      incidentDate: (data['incidentDate'] as Timestamp).toDate(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
      sceneImages: (data['sceneImages'] as List<dynamic>? ?? [])
          .map((e) => SceneImage.fromMap(e as Map<String, dynamic>))
          .toList(),
      aiResult: data['aiResult'] != null
          ? AIResult.fromMap(data['aiResult'] as Map<String, dynamic>)
          : null,
      reconstruction: data['reconstruction'] != null
          ? ReconstructionData.fromMap(
              data['reconstruction'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'officerId': officerId,
    'officerName': officerName,
    'crimeType': crimeType.name,
    'description': description,
    'location': location,
    'priority': priority.name,
    'status': status.name,
    'sceneType': sceneType.name,
    'timeOfDay': timeOfDay.name,
    'sceneNotes': sceneNotes,
    'incidentDate': Timestamp.fromDate(incidentDate),
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    'sceneImages': sceneImages.map((e) => e.toMap()).toList(),
  };

  CaseModel copyWith({
    CrimeType? crimeType,
    String? description,
    String? location,
    CasePriority? priority,
    CaseStatus? status,
    SceneType? sceneType,
    TimeOfDay? timeOfDay,
    String? sceneNotes,
    DateTime? incidentDate,
    List<SceneImage>? sceneImages,
    List<EvidenceModel>? evidence,
    AIResult? aiResult,
    ReconstructionData? reconstruction,
  }) =>
      CaseModel(
        caseId: caseId,
        officerId: officerId,
        officerName: officerName,
        crimeType: crimeType ?? this.crimeType,
        description: description ?? this.description,
        location: location ?? this.location,
        priority: priority ?? this.priority,
        status: status ?? this.status,
        sceneType: sceneType ?? this.sceneType,
        timeOfDay: timeOfDay ?? this.timeOfDay,
        sceneNotes: sceneNotes ?? this.sceneNotes,
        incidentDate: incidentDate ?? this.incidentDate,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
        sceneImages: sceneImages ?? this.sceneImages,
        evidence: evidence ?? this.evidence,
        aiResult: aiResult ?? this.aiResult,
        reconstruction: reconstruction ?? this.reconstruction,
      );
}

// ─── Dashboard Stats Model ────────────────────────────────────────────────────

class DashboardStats {
  final int totalCases;
  final int openCases;
  final int highPriority;
  final int resolved;
  final int todayCreated;
  final Map<String, int> crimeTypeDistribution;
  final Map<String, int> monthlyTrend;

  const DashboardStats({
    this.totalCases = 0,
    this.openCases = 0,
    this.highPriority = 0,
    this.resolved = 0,
    this.todayCreated = 0,
    this.crimeTypeDistribution = const {},
    this.monthlyTrend = const {},
  });

  factory DashboardStats.fromMap(Map<String, dynamic> map) => DashboardStats(
    totalCases: map['totalCases'] ?? 0,
    openCases: map['openCases'] ?? 0,
    highPriority: map['highPriority'] ?? 0,
    resolved: map['resolved'] ?? 0,
    todayCreated: map['todayCreated'] ?? 0,
    crimeTypeDistribution: Map<String, int>.from(
      map['crimeTypeDistribution'] ?? {},
    ),
    monthlyTrend: Map<String, int>.from(map['monthlyTrend'] ?? {}),
  );

  static DashboardStats get mock => const DashboardStats(
    totalCases: 230,
    openCases: 34,
    highPriority: 12,
    resolved: 180,
    todayCreated: 8,
    crimeTypeDistribution: {
      'Murder': 45,
      'Theft': 80,
      'Assault': 35,
      'Robbery': 40,
      'Cybercrime': 30,
    },
  );
}
