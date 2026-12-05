class LeadNote {
  final String text;
  final String timestamp;
  final String author;

  LeadNote({
    required this.text,
    required this.timestamp,
    required this.author,
  });

  factory LeadNote.fromJson(Map<String, dynamic> json) {
    return LeadNote(
      text: json['text'] ?? '',
      timestamp: json['timestamp'] ?? '',
      author: json['author'] ?? 'Team',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'timestamp': timestamp,
      'author': author,
    };
  }
}

class LeadModel {
  final String id;
  final String title;
  final String category; // Bank Leads, Property Leads, Machinery Leads
  final String clientName;
  final String contactPerson;
  final String phone;
  final String city;
  final String bankName;
  final String estimatedValue;
  final String status; // New, In Progress, Inspection Completed, Report Drafted, Closed
  final String assignedToId;
  final String assignedToName;
  final String createdBy;
  final List<LeadNote> notes;
  final String createdAt;

  LeadModel({
    required this.id,
    required this.title,
    required this.category,
    required this.clientName,
    required this.contactPerson,
    required this.phone,
    required this.city,
    required this.bankName,
    required this.estimatedValue,
    required this.status,
    required this.assignedToId,
    required this.assignedToName,
    required this.createdBy,
    required this.notes,
    required this.createdAt,
  });

  factory LeadModel.fromJson(Map<String, dynamic> json) {
    var rawNotes = json['notes'] as List? ?? [];
    List<LeadNote> notesList = rawNotes.map((n) => LeadNote.fromJson(n)).toList();

    return LeadModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      category: json['category'] ?? 'Bank Leads',
      clientName: json['clientName'] ?? '',
      contactPerson: json['contactPerson'] ?? '',
      phone: json['phone'] ?? '',
      city: json['city'] ?? '',
      bankName: json['bankName'] ?? '',
      estimatedValue: json['estimatedValue'] ?? '₹ 0',
      status: json['status'] ?? 'New',
      assignedToId: json['assignedToId'] ?? '',
      assignedToName: json['assignedToName'] ?? 'Unassigned',
      createdBy: json['createdBy'] ?? '',
      notes: notesList,
      createdAt: json['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'clientName': clientName,
      'contactPerson': contactPerson,
      'phone': phone,
      'city': city,
      'bankName': bankName,
      'estimatedValue': estimatedValue,
      'status': status,
      'assignedToId': assignedToId,
      'assignedToName': assignedToName,
      'createdBy': createdBy,
      'notes': notes.map((n) => n.toJson()).toList(),
      'createdAt': createdAt,
    };
  }
}
