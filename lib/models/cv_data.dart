class WorkExperience {
  final String id;
  final String role;
  final String company;
  final String location;
  final String period;
  final List<String> highlights;

  const WorkExperience({
    required this.id,
    required this.role,
    required this.company,
    required this.location,
    required this.period,
    required this.highlights,
  });

  WorkExperience copyWith({
    String? id,
    String? role,
    String? company,
    String? location,
    String? period,
    List<String>? highlights,
  }) {
    return WorkExperience(
      id: id ?? this.id,
      role: role ?? this.role,
      company: company ?? this.company,
      location: location ?? this.location,
      period: period ?? this.period,
      highlights: highlights ?? this.highlights,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'company': company,
        'location': location,
        'period': period,
        'highlights': highlights,
      };

  factory WorkExperience.fromJson(Map<String, dynamic> json) {
    return WorkExperience(
      id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      role: json['role'] as String? ?? '',
      company: json['company'] as String? ?? '',
      location: json['location'] as String? ?? '',
      period: json['period'] as String? ?? '',
      highlights: (json['highlights'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class EducationItem {
  final String id;
  final String degree;
  final String institution;
  final String year;

  const EducationItem({
    required this.id,
    required this.degree,
    required this.institution,
    required this.year,
  });

  EducationItem copyWith({
    String? id,
    String? degree,
    String? institution,
    String? year,
  }) {
    return EducationItem(
      id: id ?? this.id,
      degree: degree ?? this.degree,
      institution: institution ?? this.institution,
      year: year ?? this.year,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'degree': degree,
        'institution': institution,
        'year': year,
      };

  factory EducationItem.fromJson(Map<String, dynamic> json) {
    return EducationItem(
      id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      degree: json['degree'] as String? ?? '',
      institution: json['institution'] as String? ?? '',
      year: json['year'] as String? ?? '',
    );
  }
}

class CvData {
  final String fullName;
  final String jobTitle;
  final String phone;
  final String email;
  final String location;
  final String summary;
  final List<WorkExperience> experiences;
  final List<EducationItem> education;
  final List<String> skills;
  final List<String> certifications;
  final List<String> languages;

  const CvData({
    required this.fullName,
    required this.jobTitle,
    required this.phone,
    required this.email,
    required this.location,
    required this.summary,
    required this.experiences,
    required this.education,
    required this.skills,
    required this.certifications,
    required this.languages,
  });

  factory CvData.empty() {
    return const CvData(
      fullName: '',
      jobTitle: '',
      phone: '',
      email: '',
      location: '',
      summary: '',
      experiences: [],
      education: [],
      skills: [],
      certifications: [],
      languages: [],
    );
  }

  factory CvData.sample() {
    return const CvData(
      fullName: 'ARJUN MENON',
      jobTitle: 'Accounts Executive',
      phone: '+91 98765 43210',
      email: 'arjun.menon@example.com',
      location: 'Kochi, Kerala, India',
      summary:
          'Detail-oriented Accounts Executive with 8+ years of experience in financial accounting, GST compliance, ledger management, and monthly closing across India and the UAE. Proficient in Tally Prime and advanced spreadsheet reporting.',
      experiences: [
        WorkExperience(
          id: 'exp_1',
          role: 'Accounts Executive',
          company: 'Malabar Retail Pvt. Ltd.',
          location: 'Kochi, India',
          period: '2024 - Present',
          highlights: [
            'Manage end-to-end GST compliance including GSTR-1 and GSTR-2B reconciliations.',
            'Maintain books of accounts in Tally Prime and prepare monthly MIS reports.',
            'Oversee accounts payable/receivable and weekly bank reconciliations.',
          ],
        ),
        WorkExperience(
          id: 'exp_2',
          role: 'Assistant Accountant',
          company: 'Horizon Motors LLC',
          location: 'Dubai, UAE',
          period: '2020 - 2023',
          highlights: [
            'Handled daily sales, purchase, and journal entries with full audit readiness.',
            'Prepared VAT documentation and coordinated with external auditors.',
          ],
        ),
      ],
      education: [
        EducationItem(
          id: 'edu_1',
          degree: 'Bachelor of Commerce (B.Com)',
          institution: 'Calicut University, Kerala',
          year: '2016',
        ),
      ],
      skills: [
        'Tally Prime',
        'GST Compliance (GSTR-1, GSTR-2B)',
        'Advanced MS Excel & Google Sheets',
        'Bank Reconciliation',
        'Accounts Payable & Receivable',
        'Monthly Closing & MIS',
      ],
      certifications: [
        'Diploma in Indian & Foreign Accounting',
      ],
      languages: ['English', 'Malayalam', 'Hindi'],
    );
  }

  CvData copyWith({
    String? fullName,
    String? jobTitle,
    String? phone,
    String? email,
    String? location,
    String? summary,
    List<WorkExperience>? experiences,
    List<EducationItem>? education,
    List<String>? skills,
    List<String>? certifications,
    List<String>? languages,
  }) {
    return CvData(
      fullName: fullName ?? this.fullName,
      jobTitle: jobTitle ?? this.jobTitle,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      location: location ?? this.location,
      summary: summary ?? this.summary,
      experiences: experiences ?? this.experiences,
      education: education ?? this.education,
      skills: skills ?? this.skills,
      certifications: certifications ?? this.certifications,
      languages: languages ?? this.languages,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'jobTitle': jobTitle,
        'phone': phone,
        'email': email,
        'location': location,
        'summary': summary,
        'experiences': experiences.map((e) => e.toJson()).toList(),
        'education': education.map((e) => e.toJson()).toList(),
        'skills': skills,
        'certifications': certifications,
        'languages': languages,
      };

  factory CvData.fromJson(Map<String, dynamic> json) {
    return CvData(
      fullName: json['fullName'] as String? ?? '',
      jobTitle: json['jobTitle'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      location: json['location'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      experiences: (json['experiences'] as List<dynamic>? ?? [])
          .map((e) => WorkExperience.fromJson(e as Map<String, dynamic>))
          .toList(),
      education: (json['education'] as List<dynamic>? ?? [])
          .map((e) => EducationItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      skills: (json['skills'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      certifications:
          (json['certifications'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      languages: (json['languages'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
    );
  }
}
