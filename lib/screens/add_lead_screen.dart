import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/crm_provider.dart';

class AddLeadScreen extends StatefulWidget {
  const AddLeadScreen({super.key});

  @override
  State<AddLeadScreen> createState() => _AddLeadScreenState();
}

class _AddLeadScreenState extends State<AddLeadScreen> {
  final _formKey = GlobalKey<FormState>();

  String _title = '';
  String _category = 'Bank Leads';
  String _clientName = '';
  String _contactPerson = '';
  String _phone = '';
  String _city = '';
  String _bankName = '';
  String _estimatedValue = '₹ ';
  String _assignedToId = 'u-2';
  String _assignedToName = 'Er. Amit Verma';

  final List<String> _categories = ['Bank Leads', 'Property Leads', 'Machinery Leads'];

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final crm = Provider.of<CrmProvider>(context);

    final engineers = crm.teamMembers.isNotEmpty
        ? crm.teamMembers
        : [
            {'id': 'u-2', 'name': 'Er. Amit Verma'},
            {'id': 'u-3', 'name': 'Er. Priya Patel'}
          ];

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Add New CRM Lead', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Lead Category Picker
              const Text('Lead Category', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _category,
                    dropdownColor: const Color(0xFF1E293B),
                    style: const TextStyle(color: Colors.blueAccent, fontSize: 16, fontWeight: FontWeight.bold),
                    items: _categories.map((cat) {
                      return DropdownMenuItem(value: cat, child: Text(cat));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _category = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title
              TextFormField(
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration('Project / Valuation Title (e.g. Factory Site Valuation)'),
                validator: (v) => v == null || v.isEmpty ? 'Title is required' : null,
                onSaved: (v) => _title = v ?? '',
              ),
              const SizedBox(height: 16),

              // Client Name
              TextFormField(
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration('Client / Firm Name'),
                validator: (v) => v == null || v.isEmpty ? 'Client name is required' : null,
                onSaved: (v) => _clientName = v ?? '',
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('Contact Person'),
                      onSaved: (v) => _contactPerson = v ?? '',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      style: const TextStyle(color: Colors.white),
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration('Phone Number'),
                      onSaved: (v) => _phone = v ?? '',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('City / Location'),
                      onSaved: (v) => _city = v ?? '',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration('Bank Name (Optional)'),
                      onSaved: (v) => _bankName = v ?? '',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Estimated Value
              TextFormField(
                style: const TextStyle(color: Colors.white),
                initialValue: '₹ 1.5 Cr',
                decoration: _inputDecoration('Estimated Valuation Amount'),
                onSaved: (v) => _estimatedValue = v ?? '₹ 0',
              ),
              const SizedBox(height: 16),

              // Assign Engineer Dropdown
              const Text('Assign to Engineer / Inspector', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _assignedToId,
                    dropdownColor: const Color(0xFF1E293B),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    items: engineers.map((e) {
                      return DropdownMenuItem<String>(
                        value: e['id'],
                        child: Text(e['name']),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        final found = engineers.firstWhere((element) => element['id'] == val);
                        setState(() {
                          _assignedToId = val;
                          _assignedToName = found['name'];
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Save Button
              ElevatedButton(
                onPressed: crm.isLoading ? null : _saveLead,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: crm.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Save & Create Lead',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
      filled: true,
      fillColor: const Color(0xFF1E293B),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  void _saveLead() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final crm = Provider.of<CrmProvider>(context, listen: false);

    final leadPayload = {
      'title': _title,
      'category': _category,
      'clientName': _clientName,
      'contactPerson': _contactPerson,
      'phone': _phone,
      'city': _city,
      'bankName': _bankName,
      'estimatedValue': _estimatedValue,
      'assignedToId': _assignedToId,
      'assignedToName': _assignedToName,
      'createdBy': auth.currentUser?.name ?? 'Founder',
    };

    final success = await crm.createLead(leadPayload, auth.token ?? '');

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New Lead created and shared with Engineer!'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    }
  }
}
