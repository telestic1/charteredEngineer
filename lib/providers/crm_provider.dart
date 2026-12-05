import 'package:flutter/material.dart';
import '../models/lead.dart';
import '../services/api_service.dart';

class CrmProvider extends ChangeNotifier {
  List<LeadModel> _leads = [];
  Map<String, dynamic> _summary = {};
  List<Map<String, dynamic>> _teamMembers = [];
  bool _isLoading = false;
  String _selectedCategory = 'All';
  String _selectedStatus = 'All';
  String? _errorMessage;

  List<LeadModel> get leads => _leads;
  Map<String, dynamic> get summary => _summary;
  List<Map<String, dynamic>> get teamMembers => _teamMembers;
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;
  String get selectedStatus => _selectedStatus;
  String? get errorMessage => _errorMessage;

  // Mock initial leads fallback if offline or backend starting up
  static final List<LeadModel> _mockFallbackLeads = [
    LeadModel(
      id: 'lead-101',
      title: 'SBI Commercial Complex Valuation',
      category: 'Bank Leads',
      clientName: 'M/S Royal Infra Tech',
      contactPerson: 'Mr. Alok Nath',
      phone: '+91 9988776655',
      city: 'Mumbai',
      bankName: 'State Bank of India',
      estimatedValue: '₹ 4.5 Cr',
      status: 'In Progress',
      assignedToId: 'u-2',
      assignedToName: 'Er. Amit Verma',
      createdBy: 'Er. Rajesh Sharma (Founder)',
      notes: [
        LeadNote(text: 'Site inspection scheduled for Monday 11:00 AM', timestamp: '2026-12-05 10:30 AM', author: 'Er. Amit Verma')
      ],
      createdAt: '2026-12-04T09:00:00Z',
    ),
    LeadModel(
      id: 'lead-102',
      title: 'Industrial Plot Valuation for HDFC Loan',
      category: 'Property Leads',
      clientName: 'Sunshine Logistics',
      contactPerson: 'Deepak Shah',
      phone: '+91 9876123456',
      city: 'Pune',
      bankName: 'HDFC Bank',
      estimatedValue: '₹ 2.8 Cr',
      status: 'New',
      assignedToId: 'u-3',
      assignedToName: 'Er. Priya Patel',
      createdBy: 'Er. Rajesh Sharma (Founder)',
      notes: [
        LeadNote(text: 'Initial discussion completed. Client requested urgent report.', timestamp: '2026-12-05 02:15 PM', author: 'Er. Rajesh Sharma')
      ],
      createdAt: '2026-12-05T08:30:00Z',
    ),
    LeadModel(
      id: 'lead-103',
      title: 'CNC Heavy Machinery & Plant Appraisal',
      category: 'Machinery Leads',
      clientName: 'Precision Engineering Pvt Ltd',
      contactPerson: 'Sanjay Gupta',
      phone: '+91 9123456789',
      city: 'Ahmedabad',
      bankName: 'Bank of Baroda',
      estimatedValue: '₹ 1.2 Cr',
      status: 'Inspection Completed',
      assignedToId: 'u-2',
      assignedToName: 'Er. Amit Verma',
      createdBy: 'Er. Rajesh Sharma (Founder)',
      notes: [
        LeadNote(text: 'Photos taken and invoice raised. Draft under review by Lead CE.', timestamp: '2026-12-05 04:00 PM', author: 'Er. Amit Verma')
      ],
      createdAt: '2026-12-03T11:20:00Z',
    ),
  ];

  void setCategoryFilter(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setStatusFilter(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  Future<void> fetchLeads({String? token, String? engineerIdFilter}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await ApiService.getLeads(
      category: _selectedCategory,
      status: _selectedStatus,
      assignedToId: engineerIdFilter,
      token: token,
    );

    _isLoading = false;

    if (result['success'] == true) {
      final rawList = result['leads'] as List? ?? [];
      _leads = rawList.map((item) => LeadModel.fromJson(item)).toList();
      _summary = result['summary'] ?? {};
    } else {
      // Fallback to local mock data for smooth preview
      _leads = _mockFallbackLeads;
      _summary = {
        'total': _leads.length,
        'bankLeads': 1,
        'propertyLeads': 1,
        'machineryLeads': 1,
        'newCount': 1,
        'inProgressCount': 1,
        'completedCount': 1,
      };
    }
    notifyListeners();
  }

  Future<void> fetchTeam(String? token) async {
    if (token == null) return;
    final result = await ApiService.getTeam(token);
    if (result['success'] == true) {
      final list = result['team'] as List? ?? [];
      _teamMembers = List<Map<String, dynamic>>.from(list);
      notifyListeners();
    }
  }

  Future<bool> createLead(Map<String, dynamic> leadData, String token) async {
    _isLoading = true;
    notifyListeners();

    final result = await ApiService.createLead(leadData, token);
    _isLoading = false;

    if (result['success'] == true) {
      await fetchLeads(token: token);
      return true;
    } else {
      // Offline fallback: add to local memory
      final localLead = LeadModel.fromJson(result['lead'] ?? {
        'id': 'lead-${DateTime.now().millisecondsSinceEpoch}',
        ...leadData,
        'status': 'New',
        'createdAt': DateTime.now().toIso8601String(),
        'notes': [{'text': 'Created locally', 'timestamp': 'Just now', 'author': leadData['createdBy'] ?? 'User'}]
      });
      _leads.insert(0, localLead);
      notifyListeners();
      return true;
    }
  }

  Future<bool> updateStatus({
    required String leadId,
    required String status,
    required String note,
    required String author,
    required String token,
  }) async {
    final result = await ApiService.updateLeadStatus(
      leadId: leadId,
      status: status,
      note: note,
      author: author,
      token: token,
    );

    if (result['success'] == true) {
      await fetchLeads(token: token);
      return true;
    } else {
      // Local fallback update
      final index = _leads.indexWhere((l) => l.id == leadId);
      if (index != -1) {
        final old = _leads[index];
        final updatedNotes = List<LeadNote>.from(old.notes)
          ..add(LeadNote(text: note, timestamp: 'Just now', author: author));

        _leads[index] = LeadModel(
          id: old.id,
          title: old.title,
          category: old.category,
          clientName: old.clientName,
          contactPerson: old.contactPerson,
          phone: old.phone,
          city: old.city,
          bankName: old.bankName,
          estimatedValue: old.estimatedValue,
          status: status,
          assignedToId: old.assignedToId,
          assignedToName: old.assignedToName,
          createdBy: old.createdBy,
          notes: updatedNotes,
          createdAt: old.createdAt,
        );
        notifyListeners();
      }
      return true;
    }
  }

  Future<bool> reassignEngineer({
    required String leadId,
    required String assignedToId,
    required String assignedToName,
    required String author,
    required String token,
  }) async {
    final result = await ApiService.reassignLead(
      leadId: leadId,
      assignedToId: assignedToId,
      assignedToName: assignedToName,
      author: author,
      token: token,
    );

    if (result['success'] == true) {
      await fetchLeads(token: token);
      return true;
    } else {
      final index = _leads.indexWhere((l) => l.id == leadId);
      if (index != -1) {
        final old = _leads[index];
        final updatedNotes = List<LeadNote>.from(old.notes)
          ..add(LeadNote(text: 'Reassigned to $assignedToName', timestamp: 'Just now', author: author));

        _leads[index] = LeadModel(
          id: old.id,
          title: old.title,
          category: old.category,
          clientName: old.clientName,
          contactPerson: old.contactPerson,
          phone: old.phone,
          city: old.city,
          bankName: old.bankName,
          estimatedValue: old.estimatedValue,
          status: old.status,
          assignedToId: assignedToId,
          assignedToName: assignedToName,
          createdBy: old.createdBy,
          notes: updatedNotes,
          createdAt: old.createdAt,
        );
        notifyListeners();
      }
      return true;
    }
  }
}
