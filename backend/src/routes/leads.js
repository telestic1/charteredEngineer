const express = require('express');
const router = express.Router();

// Dynamic mock store for leads
let leads = [
  {
    id: 'lead-101',
    title: 'SBI Commercial Complex Valuation',
    category: 'Bank Leads', // Bank Leads, Property Leads, Machinery Leads
    clientName: 'M/S Royal Infra Tech',
    contactPerson: 'Mr. Alok Nath',
    phone: '+91 9988776655',
    city: 'Mumbai',
    bankName: 'State Bank of India',
    estimatedValue: '₹ 4.5 Cr',
    status: 'In Progress', // New, In Progress, Inspection Completed, Report Drafted, Closed
    assignedToId: 'u-2',
    assignedToName: 'Er. Amit Verma',
    createdBy: 'Er. Rajesh Sharma (Founder)',
    notes: [
      { text: 'Site inspection scheduled for Monday 11:00 AM', timestamp: '2026-12-05 10:30 AM', author: 'Er. Amit Verma' }
    ],
    createdAt: '2026-12-04T09:00:00Z'
  },
  {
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
      { text: 'Initial discussion completed. Client requested urgent report.', timestamp: '2026-12-05 02:15 PM', author: 'Er. Rajesh Sharma' }
    ],
    createdAt: '2026-12-05T08:30:00Z'
  },
  {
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
      { text: 'Photos taken and invoice raised. Draft under review by Lead CE.', timestamp: '2026-12-05 04:00 PM', author: 'Er. Amit Verma' }
    ],
    createdAt: '2026-12-03T11:20:00Z'
  }
];

// GET /api/leads - Fetch leads (optional category & status filters)
router.get('/', (req, res) => {
  const { category, status, assignedToId } = req.query;

  let filteredLeads = [...leads];

  if (category && category !== 'All') {
    filteredLeads = filteredLeads.filter(l => l.category.toLowerCase() === category.toLowerCase());
  }

  if (status && status !== 'All') {
    filteredLeads = filteredLeads.filter(l => l.status.toLowerCase() === status.toLowerCase());
  }

  if (assignedToId) {
    filteredLeads = filteredLeads.filter(l => l.assignedToId === assignedToId);
  }

  // Calculate summary counts
  const summary = {
    total: leads.length,
    bankLeads: leads.filter(l => l.category === 'Bank Leads').length,
    propertyLeads: leads.filter(l => l.category === 'Property Leads').length,
    machineryLeads: leads.filter(l => l.category === 'Machinery Leads').length,
    newCount: leads.filter(l => l.status === 'New').length,
    inProgressCount: leads.filter(l => l.status === 'In Progress').length,
    completedCount: leads.filter(l => l.status === 'Inspection Completed' || l.status === 'Closed').length
  };

  res.json({
    success: true,
    summary,
    leads: filteredLeads
  });
});

// GET /api/leads/:id
router.get('/:id', (req, res) => {
  const lead = leads.find(l => l.id === req.params.id);
  if (!lead) {
    return res.status(404).json({ success: false, message: 'Lead not found' });
  }
  res.json({ success: true, lead });
});

// POST /api/leads - Create new lead
router.post('/', (req, res) => {
  const { title, category, clientName, contactPerson, phone, city, bankName, estimatedValue, assignedToId, assignedToName, createdBy } = req.body;

  if (!title || !category || !clientName) {
    return res.status(400).json({ success: false, message: 'Title, Category, and Client Name are required' });
  }

  const newLead = {
    id: `lead-${Date.now()}`,
    title,
    category: category || 'Bank Leads',
    clientName,
    contactPerson: contactPerson || '',
    phone: phone || '',
    city: city || '',
    bankName: bankName || '',
    estimatedValue: estimatedValue || '₹ 0',
    status: 'New',
    assignedToId: assignedToId || 'u-2',
    assignedToName: assignedToName || 'Er. Amit Verma',
    createdBy: createdBy || 'Founder',
    notes: [
      { text: 'Lead created in CRM', timestamp: new Date().toLocaleString(), author: createdBy || 'System' }
    ],
    createdAt: new Date().toISOString()
  };

  leads.unshift(newLead);

  res.status(201).json({
    success: true,
    message: 'Lead created successfully',
    lead: newLead
  });
});

// PUT /api/leads/:id/status - Update status
router.put('/:id/status', (req, res) => {
  const { status, note, author } = req.body;
  const lead = leads.find(l => l.id === req.params.id);

  if (!lead) {
    return res.status(404).json({ success: false, message: 'Lead not found' });
  }

  if (status) lead.status = status;

  if (note) {
    lead.notes.push({
      text: note,
      timestamp: new Date().toLocaleString(),
      author: author || 'Team Member'
    });
  }

  res.json({
    success: true,
    message: 'Lead status updated successfully',
    lead
  });
});

// PUT /api/leads/:id/assign - Reassign Engineer
router.put('/:id/assign', (req, res) => {
  const { assignedToId, assignedToName, author } = req.body;
  const lead = leads.find(l => l.id === req.params.id);

  if (!lead) {
    return res.status(404).json({ success: false, message: 'Lead not found' });
  }

  lead.assignedToId = assignedToId;
  lead.assignedToName = assignedToName;
  lead.notes.push({
    text: `Reassigned to ${assignedToName}`,
    timestamp: new Date().toLocaleString(),
    author: author || 'Founder'
  });

  res.json({
    success: true,
    message: 'Engineer assigned successfully',
    lead
  });
});

module.exports = router;
