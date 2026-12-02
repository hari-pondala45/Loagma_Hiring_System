import fs from 'fs';
import path from 'path';
import { connectDB, disconnectDB } from '../config/db.js';
import { UPLOADS_DIR } from '../config/multer.js';
import { Admin } from '../models/Admin.js';
import { Job } from '../models/Job.js';
import { Applicant } from '../models/Applicant.js';
import { Application } from '../models/Application.js';
import { ApplicationHistory } from '../models/ApplicationHistory.js';
import { Note } from '../models/Note.js';
import { DEFAULT_ADMIN_SEED } from '../services/adminService.js';

function createSamplePdfBuffer(candidateName, jobTitle, email) {
  const safeText = (str) => str.replace(/[()\\]/g, ' ');
  const contentLines = [
    'BT',
    '/F1 18 Tf',
    '50 760 Td',
    `(${safeText(candidateName)}) Tj`,
    '/F1 11 Tf',
    '0 -24 Td',
    `(Email: ${safeText(email)}) Tj`,
    '0 -18 Td',
    `(Position Applied: ${safeText(jobTitle)}) Tj`,
    '0 -28 Td',
    '(Summary:) Tj',
    '0 -16 Td',
    '(Experienced builder passionate about scalable systems, clean architecture,) Tj',
    '0 -14 Td',
    '(and high-ownership startup execution. Sample seed resume for Loagma ATS.) Tj',
    'ET',
  ].join('\n');

  const objects = [];
  objects.push('1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');
  objects.push('2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n');
  objects.push(
    '3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>\nendobj\n'
  );
  objects.push(
    `4 0 obj\n<< /Length ${Buffer.byteLength(contentLines, 'utf8')} >>\nstream\n${contentLines}\nendstream\nendobj\n`
  );
  objects.push(
    '5 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n'
  );

  let pdf = '%PDF-1.4\n';
  const offsets = [0];
  for (const obj of objects) {
    offsets.push(Buffer.byteLength(pdf, 'utf8'));
    pdf += obj;
  }

  const xrefOffset = Buffer.byteLength(pdf, 'utf8');
  pdf += `xref\n0 ${objects.length + 1}\n0000000000 65535 f \n`;
  for (let i = 1; i < offsets.length; i += 1) {
    pdf += `${String(offsets[i]).padStart(10, '0')} 00000 n \n`;
  }
  pdf += `trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n${xrefOffset}\n%%EOF\n`;

  return Buffer.from(pdf, 'utf8');
}

const JOBS_SEED = [
  {
    title: 'Founding Engineer',
    department: 'Engineering',
    employmentType: 'Full-time',
    location: 'Bengaluru / Hybrid',
    isActive: true,
    description:
      'Own end-to-end architecture across backend APIs, data modeling, and product delivery alongside the founders.',
    stages: [
      'Applied',
      'Reviewing',
      'Shortlisted',
      'Interview',
      'Hired',
      'Rejected',
    ],
  },
  {
    title: 'Flutter Developer',
    department: 'Mobile & Web Engineering',
    employmentType: 'Full-time',
    location: 'Remote (India)',
    isActive: true,
    description:
      'Build responsive, high-craft Flutter Web and mobile applications with clean state management and REST API integrations.',
    stages: [
      'Applied',
      'Reviewing',
      'Portfolio & Code Review',
      'Shortlisted',
      'Interview',
      'Hired',
      'Rejected',
    ],
  },
  {
    title: 'Business Development Executive',
    department: 'Growth & Sales',
    employmentType: 'Full-time',
    location: 'Mumbai / Hybrid',
    isActive: true,
    description:
      'Drive outbound B2B pipeline, run product demos, and close strategic enterprise partnerships.',
    stages: [
      'Applied',
      'Reviewing',
      'Sales Pitch',
      'Shortlisted',
      'Interview',
      'Hired',
      'Rejected',
    ],
  },
];

const APPLICANTS_SEED = [
  { name: 'Aarav Sharma', email: 'aarav.sharma@example.com', phone: '+91 9810011001' },
  { name: 'Diya Nair', email: 'diya.nair@example.com', phone: '+91 9810011002' },
  { name: 'Rohan Kulkarni', email: 'rohan.kulkarni@example.com', phone: '+91 9810011003' },
  { name: 'Meera Iyer', email: 'meera.iyer@example.com', phone: '+91 9810011004' },
  { name: 'Vikramaditya Rao', email: 'vikram.rao@example.com', phone: '+91 9810011005' },
  { name: 'Sneha Joshi', email: 'sneha.joshi@example.com', phone: '+91 9810011006' },
  { name: 'Kabir Malhotra', email: 'kabir.malhotra@example.com', phone: '+91 9810011007' },
  { name: 'Ananya Deshmukh', email: 'ananya.deshmukh@example.com', phone: '+91 9810011008' },
  { name: 'Siddharth Verma', email: 'siddharth.verma@example.com', phone: '+91 9810011009' },
  { name: 'Pooja Krishnan', email: 'pooja.krishnan@example.com', phone: '+91 9810011010' },
  { name: 'Nikhil Bansal', email: 'nikhil.bansal@example.com', phone: '+91 9810011011' },
  { name: 'Tanvi Kapoor', email: 'tanvi.kapoor@example.com', phone: '+91 9810011012' },
];

async function runSeed() {
  await connectDB();

  // 1. Seed Demo Admin
  const admin = await Admin.findOneAndUpdate(
    { email: DEFAULT_ADMIN_SEED.email },
    {
      $setOnInsert: DEFAULT_ADMIN_SEED,
    },
    { upsert: true, new: true }
  );

  // 2. Seed Jobs
  const jobMap = new Map();
  for (const jobSeed of JOBS_SEED) {
    const job = await Job.findOneAndUpdate(
      { title: jobSeed.title },
      { $setOnInsert: jobSeed },
      { upsert: true, new: true }
    );
    jobMap.set(job.title, job);
  }

  // 3. Seed 12 Applicants
  const applicantMap = new Map();
  for (const applicantSeed of APPLICANTS_SEED) {
    const applicant = await Applicant.findOneAndUpdate(
      { email: applicantSeed.email },
      { $setOnInsert: applicantSeed },
      { upsert: true, new: true }
    );
    applicantMap.set(applicant.email, applicant);
  }

  // 4. Seed 14 Applications (demonstrating multi-job applications + varied statuses)
  const now = Date.now();
  const hoursAgo = (h) => new Date(now - h * 60 * 60 * 1000);

  const APPLICATIONS_SEED = [
    {
      email: 'aarav.sharma@example.com',
      jobTitle: 'Founding Engineer',
      status: 'Interview',
      tags: ['Backend', 'Node.js', 'High Priority'],
      coverLetter:
        'Built distributed order-processing APIs handling 40k req/min at a Series A fintech startup. Excited to shape Loagma engineering from day zero.',
      createdAt: hoursAgo(120),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(120) },
        { fromStatus: 'Applied', toStatus: 'Reviewing', note: 'Strong systems background', at: hoursAgo(96) },
        { fromStatus: 'Reviewing', toStatus: 'Shortlisted', note: 'Clean GitHub microservices repo', at: hoursAgo(72) },
        { fromStatus: 'Shortlisted', toStatus: 'Interview', note: 'Architecture round scheduled with founders', at: hoursAgo(24) },
      ],
      notes: [
        'Solid experience with MongoDB indexing and Node.js streams.',
        'Ask about multi-tenant schema trade-offs during founder interview.',
      ],
    },
    {
      email: 'diya.nair@example.com',
      jobTitle: 'Founding Engineer',
      status: 'Shortlisted',
      tags: ['Fullstack', 'MongoDB', 'Startup Fit'],
      coverLetter:
        'Previously founding tech hire at an EdTech platform. Shipped MVP to 50k active learners in 4 months.',
      createdAt: hoursAgo(108),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(108) },
        { fromStatus: 'Applied', toStatus: 'Reviewing', note: 'Initial resume screen passed', at: hoursAgo(80) },
        { fromStatus: 'Reviewing', toStatus: 'Shortlisted', note: 'Great product ownership mindset', at: hoursAgo(40) },
      ],
      notes: ['Strong product sense and clear written communication.'],
    },
    {
      email: 'rohan.kulkarni@example.com',
      jobTitle: 'Founding Engineer',
      status: 'Hired',
      tags: ['Founding Team', 'Systems', 'Offer Accepted'],
      coverLetter:
        '6 years building TypeScript/Node backends and React/Flutter client tools. Looking for high-ownership early-stage engineering.',
      createdAt: hoursAgo(240),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(240) },
        { fromStatus: 'Applied', toStatus: 'Reviewing', note: 'Standout portfolio', at: hoursAgo(210) },
        { fromStatus: 'Reviewing', toStatus: 'Shortlisted', note: 'Fast-tracked to technical deep dive', at: hoursAgo(180) },
        { fromStatus: 'Shortlisted', toStatus: 'Interview', note: 'Excellent live coding session', at: hoursAgo(140) },
        { fromStatus: 'Interview', toStatus: 'Hired', note: 'Offer extended and accepted', at: hoursAgo(48) },
      ],
      notes: ['Unanimous yes from engineering & founder panel.'],
    },
    {
      email: 'meera.iyer@example.com',
      jobTitle: 'Founding Engineer',
      status: 'Reviewing',
      tags: ['Python', 'APIs'],
      coverLetter:
        'Backend engineer specializing in Python/FastAPI and PostgreSQL, eager to transition into full-stack product engineering.',
      createdAt: hoursAgo(36),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(36) },
        { fromStatus: 'Applied', toStatus: 'Reviewing', note: 'Reviewing open-source contributions', at: hoursAgo(18) },
      ],
      notes: ['Verify comfort with Node.js / Express stack during intro call.'],
    },
    {
      email: 'vikram.rao@example.com',
      jobTitle: 'Founding Engineer',
      status: 'Applied',
      tags: ['Fresh Grad', 'MERN'],
      coverLetter:
        'Final year CS student with two internships building SaaS dashboards and REST APIs.',
      createdAt: hoursAgo(6),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(6) },
      ],
      notes: [],
    },
    {
      email: 'sneha.joshi@example.com',
      jobTitle: 'Flutter Developer',
      status: 'Interview',
      tags: ['Flutter Web', 'Provider', 'UI Craft'],
      coverLetter:
        '3.5 years crafting Flutter mobile & web apps with custom design systems and complex chart visualizations.',
      createdAt: hoursAgo(90),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(90) },
        { fromStatus: 'Applied', toStatus: 'Reviewing', note: 'Reviewed live Flutter Web demo', at: hoursAgo(70) },
        { fromStatus: 'Reviewing', toStatus: 'Portfolio & Code Review', note: 'Clean Provider & responsive layouts', at: hoursAgo(50) },
        { fromStatus: 'Portfolio & Code Review', toStatus: 'Interview', note: 'Scheduled UI architecture interview', at: hoursAgo(16) },
      ],
      notes: ['Portfolio dashboard had great typography and zero overflow issues.'],
    },
    {
      email: 'kabir.malhotra@example.com',
      jobTitle: 'Flutter Developer',
      status: 'Portfolio & Code Review',
      tags: ['Flutter', 'Dart', 'Animations'],
      coverLetter:
        'Built two consumer fintech apps in Flutter with 100k+ downloads and clean modular architecture.',
      createdAt: hoursAgo(64),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(64) },
        { fromStatus: 'Applied', toStatus: 'Reviewing', note: 'Resume screened', at: hoursAgo(48) },
        { fromStatus: 'Reviewing', toStatus: 'Portfolio & Code Review', note: 'Reviewing take-home Flutter repo', at: hoursAgo(20) },
      ],
      notes: ['Strong mobile background; checking Flutter Web responsiveness samples.'],
    },
    {
      email: 'ananya.deshmukh@example.com',
      jobTitle: 'Flutter Developer',
      status: 'Shortlisted',
      tags: ['Flutter', 'Design Systems'],
      coverLetter:
        'UI-focused Flutter engineer with strong Figma-to-code discipline and REST API integration experience.',
      createdAt: hoursAgo(78),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(78) },
        { fromStatus: 'Applied', toStatus: 'Reviewing', note: 'Good portfolio', at: hoursAgo(55) },
        { fromStatus: 'Reviewing', toStatus: 'Shortlisted', note: 'Ready for technical round', at: hoursAgo(30) },
      ],
      notes: ['Great eye for SaaS spacing and clean state management.'],
    },
    {
      email: 'siddharth.verma@example.com',
      jobTitle: 'Flutter Developer',
      status: 'Rejected',
      tags: ['Web'],
      coverLetter:
        'Frontend developer primarily experienced in WordPress and jQuery looking to learn Flutter.',
      createdAt: hoursAgo(150),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(150) },
        { fromStatus: 'Applied', toStatus: 'Reviewing', note: 'Checked experience fit', at: hoursAgo(130) },
        { fromStatus: 'Reviewing', toStatus: 'Rejected', note: 'Lacks production Dart/Flutter experience', at: hoursAgo(110) },
      ],
      notes: ['Politely pass for now; need immediate Flutter Web productivity.'],
    },
    {
      email: 'pooja.krishnan@example.com',
      jobTitle: 'Business Development Executive',
      status: 'Sales Pitch',
      tags: ['B2B SaaS', 'Outbound'],
      coverLetter:
        '4 years driving B2B SaaS pipeline across mid-market HR and ops teams, consistently hitting 125% quota.',
      createdAt: hoursAgo(72),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(72) },
        { fromStatus: 'Applied', toStatus: 'Reviewing', note: 'Strong quota history', at: hoursAgo(54) },
        { fromStatus: 'Reviewing', toStatus: 'Sales Pitch', note: 'Mock discovery call scheduled', at: hoursAgo(22) },
      ],
      notes: ['Impressive enterprise outreach playbook shared in cover letter.'],
    },
    {
      email: 'nikhil.bansal@example.com',
      jobTitle: 'Business Development Executive',
      status: 'Applied',
      tags: ['Enterprise', 'Partnerships'],
      coverLetter:
        'Account executive experienced in SaaS enterprise deals and founder-led sales acceleration.',
      createdAt: hoursAgo(4),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(4) },
      ],
      notes: [],
    },
    {
      email: 'tanvi.kapoor@example.com',
      jobTitle: 'Business Development Executive',
      status: 'Shortlisted',
      tags: ['Growth', 'Demos'],
      coverLetter:
        'Built outbound SDR playbooks from scratch for two B2B SaaS startups in Bengaluru.',
      createdAt: hoursAgo(96),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(96) },
        { fromStatus: 'Applied', toStatus: 'Reviewing', note: 'Good outbound metrics', at: hoursAgo(68) },
        { fromStatus: 'Reviewing', toStatus: 'Shortlisted', note: 'Strong mock pitch feedback', at: hoursAgo(28) },
      ],
      notes: ['Very articulate during mock product walkthrough.'],
    },
    // Multi-job applications (same applicant applying to a second role)
    {
      email: 'diya.nair@example.com',
      jobTitle: 'Flutter Developer',
      status: 'Applied',
      tags: ['Cross-functional', 'Flutter'],
      coverLetter:
        'Also applying for the Flutter Developer role as I have shipped production Flutter Web admin portals.',
      createdAt: hoursAgo(12),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(12) },
      ],
      notes: ['Already shortlisted for Founding Engineer; keep both pipelines synced.'],
    },
    {
      email: 'vikram.rao@example.com',
      jobTitle: 'Flutter Developer',
      status: 'Reviewing',
      tags: ['Mobile', 'Internship'],
      coverLetter:
        'Built two Flutter apps during my college hackathon and summer internship.',
      createdAt: hoursAgo(14),
      history: [
        { fromStatus: null, toStatus: 'Applied', note: 'Application submitted via careers portal', at: hoursAgo(14) },
        { fromStatus: 'Applied', toStatus: 'Reviewing', note: 'Checking hackathon Flutter project', at: hoursAgo(8) },
      ],
      notes: [],
    },
  ];

  let createdApplications = 0;
  let createdHistory = 0;
  let createdNotes = 0;

  for (const item of APPLICATIONS_SEED) {
    const applicant = applicantMap.get(item.email);
    const job = jobMap.get(item.jobTitle);
    if (!applicant || !job) continue;

    const slug = `${applicant.email.split('@')[0]}-${job.title
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')}`;
    const resumeFileName = `seed-${slug}.pdf`;
    const resumeDiskPath = path.join(UPLOADS_DIR, resumeFileName);
    const pdfBuffer = createSamplePdfBuffer(
      applicant.name,
      job.title,
      applicant.email
    );

    if (!fs.existsSync(resumeDiskPath)) {
      fs.writeFileSync(resumeDiskPath, pdfBuffer);
    }

    let application = await Application.findOne({
      applicantId: applicant._id,
      jobId: job._id,
    });

    if (!application) {
      application = await Application.create({
        applicantId: applicant._id,
        jobId: job._id,
        resumeUrl: resumeFileName,
        resumeOriginalName: `${applicant.name.replace(/\s+/g, '_')}_Resume.pdf`,
        resumeMimeType: 'application/pdf',
        resumeSize: pdfBuffer.length,
        coverLetter: item.coverLetter,
        status: item.status,
        tags: item.tags,
        createdAt: item.createdAt,
        updatedAt: item.createdAt,
      });
      createdApplications += 1;
    }

    const existingHistoryCount = await ApplicationHistory.countDocuments({
      applicationId: application._id,
    });
    if (existingHistoryCount === 0) {
      for (const h of item.history) {
        await ApplicationHistory.create({
          applicationId: application._id,
          fromStatus: h.fromStatus,
          toStatus: h.toStatus,
          changedBy: admin._id,
          note: h.note,
          createdAt: h.at,
        });
        createdHistory += 1;
      }
    }

    const existingNotesCount = await Note.countDocuments({
      applicationId: application._id,
    });
    if (existingNotesCount === 0) {
      for (const content of item.notes) {
        await Note.create({
          applicationId: application._id,
          adminId: admin._id,
          content,
        });
        createdNotes += 1;
      }
    }
  }

  const [totalAdmins, totalJobs, totalApplicants, totalApplications, totalHistory, totalNotes] =
    await Promise.all([
      Admin.countDocuments(),
      Job.countDocuments(),
      Applicant.countDocuments(),
      Application.countDocuments(),
      ApplicationHistory.countDocuments(),
      Note.countDocuments(),
    ]);

  console.log('\n[Seed] Loagma Hiring System seed completed cleanly!');
  console.log(`[Seed] Newly created -> Applications: ${createdApplications}, History: ${createdHistory}, Notes: ${createdNotes}`);
  console.log(
    `[Seed] Totals in DB  -> Admins: ${totalAdmins}, Jobs: ${totalJobs}, Applicants: ${totalApplicants}, Applications: ${totalApplications}, History: ${totalHistory}, Notes: ${totalNotes}\n`
  );

  await disconnectDB();
}

runSeed().catch(async (error) => {
  console.error('[Seed] Failed:', error);
  await disconnectDB();
  process.exit(1);
});
