import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/crm_provider.dart';
import 'leads_screen.dart';
import 'add_lead_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final crm = Provider.of<CrmProvider>(context, listen: false);

      final filterEngineerId = auth.currentUser?.isFounder == true ? null : auth.currentUser?.id;
      crm.fetchLeads(token: auth.token, engineerIdFilter: filterEngineerId);
      if (auth.currentUser?.isFounder == true) {
        crm.fetchTeam(auth.token);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final crm = Provider.of<CrmProvider>(context);
    final user = auth.currentUser;

    if (user == null) {
      return const LoginScreen();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              user.isFounder ? 'Role: Founder / Lead CE' : 'Role: Field Valuation Engineer',
              style: TextStyle(fontSize: 12, color: Colors.blueAccent.shade100),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh CRM',
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              final filterId = user.isFounder ? null : user.id;
              crm.fetchLeads(token: auth.token, engineerIdFilter: filterId);
            },
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: () async {
              await auth.logout();
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.isFounder ? 'CE Firm Master Overview' : 'My Assigned Inspections',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          user.isFounder
                              ? 'Manage Bank, Property & Machinery leads and assign to team.'
                              : 'Review site visit inquiries, take site photos & update report status.',
                          style: const TextStyle(fontSize: 13, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.folder_special, size: 48, color: Colors.white38),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Summary Stats Row
            const Text(
              'CRM Metrics Overview',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatCard(
                  title: 'Bank Leads',
                  count: '${crm.summary['bankLeads'] ?? 0}',
                  icon: Icons.account_balance,
                  color: Colors.blueAccent,
                  onTap: () => _openCategory('Bank Leads'),
                ),
                const SizedBox(width: 10),
                _buildStatCard(
                  title: 'Property',
                  count: '${crm.summary['propertyLeads'] ?? 0}',
                  icon: Icons.location_city,
                  color: Colors.orangeAccent,
                  onTap: () => _openCategory('Property Leads'),
                ),
                const SizedBox(width: 10),
                _buildStatCard(
                  title: 'Machinery',
                  count: '${crm.summary['machineryLeads'] ?? 0}',
                  icon: Icons.precision_manufacturing,
                  color: const Color(0xFF2A8C6B),
                  onTap: () => _openCategory('Machinery Leads'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Category Shortcuts Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Lead Categories',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                TextButton(
                  onPressed: () => _openCategory('All'),
                  child: const Text('View All Leads', style: TextStyle(color: Colors.blueAccent)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            _buildCategoryTile(
              title: 'Bank Valuation Leads',
              subtitle: 'Bank credit verification, mortgage valuation reports',
              icon: Icons.account_balance_rounded,
              color: Colors.blueAccent,
              count: crm.summary['bankLeads'] ?? 0,
              onTap: () => _openCategory('Bank Leads'),
            ),
            const SizedBox(height: 10),
            _buildCategoryTile(
              title: 'Property Valuation Leads',
              subtitle: 'Residential, commercial, industrial land valuation',
              icon: Icons.home_work_rounded,
              color: Colors.orangeAccent,
              count: crm.summary['propertyLeads'] ?? 0,
              onTap: () => _openCategory('Property Leads'),
            ),
            const SizedBox(height: 10),
            _buildCategoryTile(
              title: 'Plant & Machinery Leads',
              subtitle: 'Heavy machinery, factory equipment & visa valuation',
              icon: Icons.build_circle_rounded,
              color: Colors.tealAccent,
              count: crm.summary['machineryLeads'] ?? 0,
              onTap: () => _openCategory('Machinery Leads'),
            ),

            // Team allocation section for Founder
            if (user.isFounder && crm.teamMembers.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Engineering Team Members',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: crm.teamMembers.length,
                itemBuilder: (context, index) {
                  final member = crm.teamMembers[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blueAccent.withOpacity(0.2),
                        child: Text(
                          member['name'][0],
                          style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(member['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      subtitle: Text(member['specialization'] ?? '', style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${member['activeLeadsCount'] ?? 0} Active Leads',
                          style: const TextStyle(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: user.isFounder
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddLeadScreen()),
                );
              },
              backgroundColor: Colors.blueAccent,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('New Lead', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }

  Widget _buildStatCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 10),
              Text(
                count,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required int count,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count Leads',
                style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white38),
          ],
        ),
      ),
    );
  }

  void _openCategory(String category) {
    final crm = Provider.of<CrmProvider>(context, listen: false);
    crm.setCategoryFilter(category);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LeadsScreen()),
    );
  }
}
