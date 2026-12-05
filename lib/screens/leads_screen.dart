import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/crm_provider.dart';
import '../models/lead.dart';
import 'lead_detail_screen.dart';
import 'add_lead_screen.dart';

class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  final List<String> _categories = ['All', 'Bank Leads', 'Property Leads', 'Machinery Leads'];
  final List<String> _statuses = ['All', 'New', 'In Progress', 'Inspection Completed', 'Closed'];

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final crm = Provider.of<CrmProvider>(context);
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('CRM Leads Management', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Category Filter Chips
          Container(
            color: const Color(0xFF1E293B),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((cat) {
                  final isSelected = crm.selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      selectedColor: Colors.blueAccent,
                      backgroundColor: const Color(0xFF0F172A),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey.shade400,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          crm.setCategoryFilter(cat);
                          crm.fetchLeads(
                            token: auth.token,
                            engineerIdFilter: user?.isFounder == true ? null : user?.id,
                          );
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Status Filter Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: const Color(0xFF0F172A),
            child: Row(
              children: [
                const Text('Status Filter: ', style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: crm.selectedStatus,
                      dropdownColor: const Color(0xFF1E293B),
                      style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold),
                      items: _statuses.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          crm.setStatusFilter(val);
                          crm.fetchLeads(
                            token: auth.token,
                            engineerIdFilter: user?.isFounder == true ? null : user?.id,
                          );
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Leads List
          Expanded(
            child: crm.isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
                : crm.leads.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.inbox, size: 64, color: Colors.white30),
                            const SizedBox(height: 12),
                            Text(
                              'No leads found in this category',
                              style: TextStyle(color: Colors.grey.shade400, fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: crm.leads.length,
                        itemBuilder: (context, index) {
                          final lead = crm.leads[index];
                          return _buildLeadCard(lead, context);
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: user?.isFounder == true
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddLeadScreen()),
                );
              },
              backgroundColor: Colors.blueAccent,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildLeadCard(LeadModel lead, BuildContext context) {
    Color categoryColor;
    IconData categoryIcon;

    switch (lead.category) {
      case 'Bank Leads':
        categoryColor = Colors.blueAccent;
        categoryIcon = Icons.account_balance;
        break;
      case 'Property Leads':
        categoryColor = Colors.orangeAccent;
        categoryIcon = Icons.home_work;
        break;
      case 'Machinery Leads':
      default:
        categoryColor = Colors.tealAccent;
        categoryIcon = Icons.build;
        break;
    }

    Color statusColor;
    switch (lead.status) {
      case 'New':
        statusColor = Colors.purpleAccent;
        break;
      case 'In Progress':
        statusColor = Colors.blueAccent;
        break;
      case 'Inspection Completed':
        statusColor = Colors.amber;
        break;
      case 'Closed':
      default:
        statusColor = Colors.greenAccent;
        break;
    }

    return Card(
      color: const Color(0xFF1E293B),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => LeadDetailScreen(lead: lead)),
          );
        },
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: categoryColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(categoryIcon, size: 14, color: categoryColor),
                        const SizedBox(width: 6),
                        Text(
                          lead.category,
                          style: TextStyle(color: categoryColor, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      lead.status,
                      style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                lead.title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.business, size: 14, color: Colors.white54),
                  const SizedBox(width: 4),
                  Text(lead.clientName, style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                  const SizedBox(width: 12),
                  const Icon(Icons.location_on, size: 14, color: Colors.white54),
                  const SizedBox(width: 4),
                  Text(lead.city, style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                ],
              ),
              const Divider(color: Colors.white12, height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 12,
                        backgroundColor: Colors.blueAccent,
                        child: Icon(Icons.person, size: 14, color: Colors.white),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Assigned: ${lead.assignedToName}',
                        style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  Text(
                    lead.estimatedValue,
                    style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
