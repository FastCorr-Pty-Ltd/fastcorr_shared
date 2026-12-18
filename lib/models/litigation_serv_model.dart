import 'package:cloud_firestore/cloud_firestore.dart';

class LitigationServiceModel {
  final String? id;
  final String category;
  final String serviceName;
  final int phase;
  final int scaleB; // Stored as cents/minor value
  final int scaleC; // Stored as cents/minor value
  final int scaleD; // Stored as cents/minor value
  final int? serve; // Stored as cents/minor value
  final int? serveAndFile; // Stored as cents/minor value

  /// Alias used by the admin app.
  String? get serviceId => id;

  LitigationServiceModel({
    String? id,
    String? serviceId,
    required this.category,
    required this.serviceName,
    required this.phase,
    required this.scaleB,
    required this.scaleC,
    required this.scaleD,
    this.serve,
    this.serveAndFile,
  }) : id = id ?? serviceId;

  factory LitigationServiceModel.fromJson(Map<String, dynamic> json) {
    return LitigationServiceModel(
      id: json['id'] ?? json['serviceId'] ?? '',
      category: json['category'] ?? '',
      serviceName: json['serviceName'] ?? '',
      phase: json['phase'] ?? 0,
      scaleB: json['scaleB'] ?? 0,
      scaleC: json['scaleC'] ?? 0,
      scaleD: json['scaleD'] ?? 0,
      serve: json['serve'] ?? 0,
      serveAndFile: json['serveAndFile'] ?? 0,
    );
  }

  factory LitigationServiceModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>? ?? <String, dynamic>{};
    return LitigationServiceModel(
      id: (data['id'] as String?)?.isNotEmpty == true
          ? data['id'] as String
          : snapshot.id,
      category: data['category'] ?? '',
      serviceName: data['serviceName'] ?? '',
      phase: data['phase'] ?? 0,
      scaleB: data['scaleB'] ?? 0,
      scaleC: data['scaleC'] ?? 0,
      scaleD: data['scaleD'] ?? 0,
      serve: data['serve'] ?? 0,
      serveAndFile: data['serveAndFile'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'serviceName': serviceName,
      'phase': phase,
      'scaleB': scaleB,
      'scaleC': scaleC,
      'scaleD': scaleD,
      'serve': serve,
      'serveAndFile': serveAndFile,
    };
  }

  LitigationServiceModel copyWith({
    String? id,
    String? serviceId,
    String? category,
    String? serviceName,
    int? phase,
    int? scaleB,
    int? scaleC,
    int? scaleD,
    int? serve,
    int? serveAndFile,
  }) {
    return LitigationServiceModel(
      id: id ?? serviceId ?? this.id,
      category: category ?? this.category,
      serviceName: serviceName ?? this.serviceName,
      phase: phase ?? this.phase,
      scaleB: scaleB ?? this.scaleB,
      scaleC: scaleC ?? this.scaleC,
      scaleD: scaleD ?? this.scaleD,
      serve: serve ?? this.serve,
      serveAndFile: serveAndFile ?? this.serveAndFile,
    );
  }
}

final List<LitigationServiceModel> correspondentServices = [
  // Phase 1: PRE-LITIGATION (prices in cents)
  LitigationServiceModel(
    category: 'PRE-LITIGATION',
    serviceName: 'TAKING INSTRUCTIONS',
    phase: 1,
    scaleB: 71330, // R713.30 in cents
    scaleC: 89390, // R893.90 in cents
    scaleD: 111790, // R1117.90 in cents
  ),
  LitigationServiceModel(
    category: 'PRE-LITIGATION',
    serviceName: 'REGISTERED LETTER OF DEMAND',
    phase: 1,
    scaleB: 5600, // R56.00 in cents
    scaleC: 5600, // R56.00 in cents
    scaleD: 7800, // R78.00 in cents
  ),
  LitigationServiceModel(
    category: 'PRE-LITIGATION',
    serviceName: 'SIMPLE SUMMONS (INCL LETTER OF DEMAND)',
    phase: 1,
    scaleB: 92190, // R921.90 in cents
    scaleC: 92190, // R921.90 in cents
    scaleD: 143780, // R1437.80 in cents
  ),
  LitigationServiceModel(
    category: 'PRE-LITIGATION',
    serviceName: 'COMBINED SUMMONS(INCLUDING LETTER OF DEMAND)',
    phase: 1,
    scaleB: 123900, // R1239.00 in cents
    scaleC: 123900, // R1239.00 in cents
    scaleD: 193060, // R1930.60 in cents
  ),
  LitigationServiceModel(
    category: 'PRE-LITIGATION',
    serviceName: 'SERVE NOTICE OF AGREEMENT OR OPPOSISTION TO MEDIATION',
    phase: 1,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'PRE-LITIGATION',
    serviceName: 'APPLICATION FOR DEFAULT JUDGMENT',
    phase: 1,
    scaleB: 14610, // R146.10 in cents
    scaleC: 14610, // R146.10 in cents
    scaleD: 30960, // R309.60 in cents
  ),
  LitigationServiceModel(
    category: 'PRE-LITIGATION',
    serviceName: 'APPLICATION SUMMARY JUDGMENT',
    phase: 1,
    scaleB: 14610, // R146.10 in cents
    scaleC: 14610, // R146.10 in cents
    scaleD: 30960, // R309.60 in cents
  ),
  LitigationServiceModel(
    category: 'PRE-LITIGATION',
    serviceName: 'WARRANT OF EXECUTION',
    phase: 1,
    scaleB: 15400, // R154.00 in cents
    scaleC: 15400, // R154.00 in cents
    scaleD: 15400, // R154.00 in cents
  ),

  // Phase 2: PLEADINGS (prices in cents)
  LitigationServiceModel(
    category: 'PLEADINGS',
    serviceName: 'SERVE PLEA TO CLAIM',
    phase: 2,
    scaleB: 20000, // R200.00 in cents
    scaleC: 20000, // R200.00 in cents
    scaleD: 20000, // R200.00 in cents
  ),
  LitigationServiceModel(
    category: 'PLEADINGS',
    serviceName: 'SERVE AND FILE PLEA TO CLAIM',
    phase: 2,
    scaleB: 25000, // R250.00 in cents
    scaleC: 25000, // R250.00 in cents
    scaleD: 25000, // R250.00 in cents
  ),
  LitigationServiceModel(
    category: 'PLEADINGS',
    serviceName: 'SERVE PLEA TO COUNTER-CLAIM',
    phase: 2,
    scaleB: 20000, // R200.00 in cents
    scaleC: 20000, // R200.00 in cents
    scaleD: 20000, // R200.00 in cents
  ),
  LitigationServiceModel(
    category: 'PLEADINGS',
    serviceName: 'SERVE AND FILE PLEA TO COUNTER-CLAIM',
    phase: 2,
    scaleB: 25000, // R250.00 in cents
    scaleC: 25000, // R250.00 in cents
    scaleD: 25000, // R250.00 in cents
  ),
  LitigationServiceModel(
    category: 'PLEADINGS',
    serviceName: 'SERVE REPLICATION TO PLEA',
    phase: 2,
    scaleB: 20000, // R200.00 in cents
    scaleC: 20000, // R200.00 in cents
    scaleD: 20000, // R200.00 in cents
  ),
  LitigationServiceModel(
    category: 'PLEADINGS',
    serviceName: 'SERVE AND FILE REPLICATION TO PLEA',
    phase: 2,
    scaleB: 25000, // R250.00 in cents
    scaleC: 25000, // R250.00 in cents
    scaleD: 25000, // R250.00 in cents
  ),
  LitigationServiceModel(
    category: 'PLEADINGS',
    serviceName: 'SERVE EXCEPTIONS',
    phase: 2,
    scaleB: 20000, // R200.00 in cents
    scaleC: 20000, // R200.00 in cents
    scaleD: 20000, // R200.00 in cents
  ),
  LitigationServiceModel(
    category: 'PLEADINGS',
    serviceName: 'SERVE AND FILE EXCEPTION',
    phase: 2,
    scaleB: 25000, // R250.00 in cents
    scaleC: 25000, // R250.00 in cents
    scaleD: 25000, // R250.00 in cents
  ),

  // Phase 3: NOTICES (prices in cents)
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE NOTICE OF INTENTION TO DEFEND (UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE AND FILE NOTICE OF INTENTION TO DEFEND (UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE NOTICE IN TERMS OF RULE 23(15) (UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName:
        'SERVE AND FILE NOTICE IN TERMS OF RULE 23(15) (UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE REPLY TO NOTICE OF RULE 23(15) (UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName:
        'SERVE AND FILE REPLY TO NOTICE OF RULE 23(15) (UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE NOTICE OF BAR (UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE AND FILE NOTICE OF BAR (UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE NOTICE IN TERMS OF RULE 23(1)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE AND FILE NOTICE IN TERMS OF RULE 23(1)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE NOTICE IN TERMS OF RULE 23(6) (UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE AND FILE NOTICE IN TERMS OF RULE 23(6)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE NOTICE IN TERMS OF RULE 23(9)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE AND FILE NOTICE IN TERMS OF RULE 23(9)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE NOTICE IN TERMS OF RULE 23(11)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE AND FILE NOTICE IN TERMS OF RULE 23(11)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE NOTICE IN TERMS OF RULE 24(9)(a)(b)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName:
        'SERVE AND FILE NOTICE IN TERMS OF RULE 24(9)(a)(b)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE NOTICE IN TERMS OF RULE 24(10)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE AND FILE NOTICE IN TERMS OF RULE 24(10)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE NOTICE IN TERMS OF RULE 55(A)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE AND FILE NOTICE IN TERMS OF RULE 55(A)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE NOTICE IN TERMS OF RULE 16(2)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE AND FILE NOTICE IN TERMS OF RULE 16(2)(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE NOTICE TO OPPOSE(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE AND FILE NOTICE TO OPPOSE(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE FILLING NOTICES AND AFFIDAVITS(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE AND FILE FILLING NOTICES AND AFFIDAVITS(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE NOTICE IN TERMS OF RULE 22A(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'NOTICES',
    serviceName: 'SERVE AND FILE NOTICE IN TERMS OF RULE 22A(UPLOAD E-COPY)',
    phase: 3,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),

  // Phase 4: APPLICATIONS (prices in cents)
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE APPLICATION FOR A PRE-TRIAL DATE ((UPLOAD E-COPY)',
    phase: 4,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE AND LODGE APPLICATION FOR A PRE-TRIAL DATE',
    phase: 4,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE APPLICATION FOR A TRIAL DATE',
    phase: 4,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE AND LODGE APPLICATION FOR A TRIAL DATE',
    phase: 4,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE APPLICATION TO COMPEL RULE 16(4)',
    phase: 4,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE AND LODGE APPLICATION TO COMPEL RULE 16(4)',
    phase: 4,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE RULE 18(7) APPLICATION',
    phase: 4,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE AND LODGE RULE 18(7) APPLICATION',
    phase: 4,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE APPLICATION IN TERMS OF RULE 23(8)',
    phase: 4,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE AND LODGE APPLICATION IN TERMS OF RULE 23(8)',
    phase: 4,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE APPLICATION IN TERMS OF RULE 27(6)',
    phase: 4,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE AND FILE APPLICATION IN TERMS OF RULE 27(6)',
    phase: 4,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE APPLICATION IN TERMS OF RULE 28',
    phase: 4,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE AND FILE APPLICATION IN TERMS OF RULE 29',
    phase: 4,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE APLICATION TO COMPEL IN TERMS OF RULE 60(2)',
    phase: 4,
    scaleB: 8500, // R85.00 in cents
    scaleC: 8500, // R85.00 in cents
    scaleD: 8500, // R85.00 in cents
    serve: 8500, // R85.00 in cents
  ),
  LitigationServiceModel(
    category: 'APPLICATIONS',
    serviceName: 'SERVE AND FILE APLICATION TO COMPEL IN TERMS OF RULE 60(2)',
    phase: 4,
    scaleB: 13500, // R135.00 in cents
    scaleC: 13500, // R135.00 in cents
    scaleD: 13500, // R135.00 in cents
    serveAndFile: 13500, // R135.00 in cents
  ),

  // Phase 5: COURT APPEARANCES (prices in cents)
  LitigationServiceModel(
    category: 'COURT APPEARANCES',
    serviceName: 'CASE FLOW MANAGEMENT (@R229 PER 15 MIN) 60 MIN',
    phase: 5,
    scaleB: 91600, // R916.00 in cents
    scaleC: 91600, // R916.00 in cents
    scaleD: 91600, // R916.00 in cents
  ),
  LitigationServiceModel(
    category: 'COURT APPEARANCES',
    serviceName: 'PRE-TRIAL CONFERENCES@R229 PER 15 MIN (60 MIN)',
    phase: 5,
    scaleB: 91600, // R916.00 in cents
    scaleC: 91600, // R916.00 in cents
    scaleD: 91600, // R916.00 in cents
  ),
  LitigationServiceModel(
    category: 'COURT APPEARANCES',
    serviceName: 'MEDIATION (@R1000 PER 60 MIN) 8HOURS',
    phase: 5,
    scaleB: 800000, // R8000.00 in cents
    scaleC: 800000, // R8000.00 in cents
    scaleD: 800000, // R8000.00 in cents
  ),
  LitigationServiceModel(
    category: 'COURT APPEARANCES',
    serviceName: 'TRIALS (DAY FEE)',
    phase: 5,
    scaleB: 550000, // R5500.00 in cents
    scaleC: 850000, // R8500.00 in cents
    scaleD: 1200000, // R12000.00 in cents
  ),

  // Phase 5: MOTIONS (prices in cents)
  LitigationServiceModel(
    category: 'MOTIONS',
    serviceName: 'UNOPPOSED',
    phase: 5,
    scaleB: 150000, // R1500.00 in cents
    scaleC: 150000, // R1500.00 in cents
    scaleD: 150000, // R1500.00 in cents
  ),
  LitigationServiceModel(
    category: 'MOTIONS',
    serviceName: 'OPPOSED',
    phase: 5,
    scaleB: 250000, // R2500.00 in cents
    scaleC: 250000, // R2500.00 in cents
    scaleD: 250000, // R2500.00 in cents
  ),
];
