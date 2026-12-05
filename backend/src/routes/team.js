const express = require('express');
const router = express.Router();

const teamMembers = [
  {
    id: 'u-2',
    name: 'Er. Amit Verma',
    email: 'engineer@ce.com',
    role: 'Engineer',
    phone: '+91 9812345678',
    specialization: 'Bank Valuation & Machinery Appraisal',
    activeLeadsCount: 3
  },
  {
    id: 'u-3',
    name: 'Er. Priya Patel',
    email: 'priya@ce.com',
    role: 'Engineer',
    phone: '+91 9898989898',
    specialization: 'Property Valuation & Structural Audit',
    activeLeadsCount: 2
  }
];

// GET /api/team
router.get('/', (req, res) => {
  res.json({
    success: true,
    team: teamMembers
  });
});

module.exports = router;
