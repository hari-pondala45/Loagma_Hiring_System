# Loagma Hiring Management System (ATS)

A full-stack **Applicant Tracking System (ATS)** built for the Loagma Founding Engineer take-home assignment. It provides a hiring team back-office dashboard for managing candidates, job pipelines, resumes, stage history, tags, and internal team notes behind Loagma's public careers application form.

---

## Project Overview

The Loagma Hiring Management System connects a structured **Node.js + Express + MongoDB** REST API with a modern, responsive **Flutter Web** SaaS admin workspace.

### Main Features

- **Real-Time Hiring Dashboard**: Live MongoDB-aggregated KPIs (`Total`, `Applied`, `Reviewing`, `Shortlisted`, `Interview`, `Hired`, `Rejected`), interactive *Applications by Job Role* bar chart, *Stage Distribution* donut chart, and recent submissions feed.
- **Candidate & Application Management**: Full-text search across candidate name, email, and phone; filter by job role, hiring stage, and custom tags; server-side sorting and pagination; plus a built-in *"New Application"* simulator supporting real PDF/DOC/DOCX file uploads.
- **Candidate Profile & Hiring Workflow**:
  - View candidate contact metadata, cover letter, and tags.
  - Inline PDF preview modal and direct download for PDF/DOC/DOCX resumes via a protected backend stream endpoint.
  - Dynamic **job-specific hiring stage pipeline** transitions with optional transition notes.
  - Chronological **Stage History Timeline** and **Private Internal Notes** persisted in MongoDB.
- **Jobs & Custom Pipeline Configuration**: Create and edit job roles, toggle active/paused state, and customize ordered hiring stages per role (e.g., `Portfolio & Code Review` for *Flutter Developer*, `Sales Pitch` for *Business Development Executive*).

---

## Screenshots

> _Placeholder section — capture screenshots after running the local app for your submission or repository._

- `[Screenshot 1: Hiring Overview Dashboard — KPI Cards, Bar & Donut Charts]`
- `[Screenshot 2: Applications Data Table — Search, Stage/Job/Tag Filters & Pagination]`
- `[Screenshot 3: Candidate Details — Hiring Pipeline Stepper, Resume Preview, Internal Notes & Stage History]`
- `[Screenshot 4: Jobs & Custom Pipelines Management]`

---

## Architecture

```text
┌─────────────────────────────┐         REST / JSON + Multipart         ┌──────────────────────────────┐
│  Flutter Web Admin Portal   │ ──────────────────────────────────────▶ │   Express.js REST API        │
│  (loagma_admin/)            │                                         │   (loagma_backend/)          │
│                             │ ◀────────────────────────────────────── │                              │
│  • Provider State Mgmt      │   JSON Envelope + Resume Stream (PDF)   │  • express-validator         │
│  • fl_chart Analytics       │                                         │  • Multer Disk Uploads       │
│  • Responsive SaaS Shell    │                                         │  • Mongoose ODM Services     │
└─────────────────────────────┘                                         └──────────────┬───────────────┘
                                                                                       │
                                                                                       ▼
                                                                        ┌──────────────────────────────┐
                                                                        │  MongoDB (loagma_hiring)     │
                                                                        │                              │
                                                                        │  • applicants                │
                                                                        │  • jobs                      │
                                                                        │  • applications              │
                                                                        │  • admins                    │
                                                                        │  • applicationhistories      │
                                                                        │  • notes                     │
                                                                        └──────────────────────────────┘
```

---

## Technology Stack

### Backend (`loagma_backend/`)
- **Node.js** (ES Modules) & **Express.js**
- **MongoDB** & **Mongoose**
- **Multer** (file uploads stored outside MongoDB on local disk)
- **express-validator** (request validation)
- **Helmet**, **CORS**, **Morgan**, **express-rate-limit**, **dotenv**

### Frontend (`loagma_admin/`)
- **Flutter Web** (Dart 3, Material 3)
- **Provider** (clean separation between API services, state, and widgets)
- **http** (centralized `ApiService` with configurable `API_BASE_URL`)
- **fl_chart** (bar and donut analytics charts)
- **google_fonts**, **intl**, **file_picker**, **web**

---

## Folder Structure

```text
Loagma Hiring System/
├── ASSUMPTIONS.md                  # Engineering assumptions & design decisions
├── DEMO_SCRIPT.md                  # 2–3 minute demo recording guide
├── README.md                       # Root project documentation
├── .gitignore
├── loagma_backend/
│   ├── src/
│   │   ├── config/                 # env.js, db.js, multer.js
│   │   ├── controllers/            # Route handlers
│   │   ├── middleware/             # errorHandler, notFound, rateLimiter, validateRequest
│   │   ├── models/                 # 6 Mongoose schemas & indexes
│   │   ├── routes/                 # Express routers
│   │   ├── services/               # Business logic & MongoDB aggregations
│   │   ├── utils/                  # ApiError, ApiResponse, asyncHandler, seed.js
│   │   └── validators/             # express-validator chains
│   ├── uploads/                    # Uploaded & seeded resume files (gitignored)
│   ├── .env.example
│   ├── .gitignore
│   ├── package.json
│   ├── README.md
│   └── server.js
└── loagma_admin/
    ├── lib/
    │   ├── config/                 # AppConfig (API_BASE_URL)
    │   ├── models/                 # Typed Dart models
    │   ├── providers/              # DashboardProvider, ApplicationProvider, JobProvider
    │   ├── screens/                # Dashboard, Applications, CandidateDetails, Jobs, Settings
    │   ├── services/               # ApiService, WebFileHelper
    │   ├── theme/                  # SaaS color palette & typography
    │   ├── widgets/                # Reusable UI cards, tables, charts, dialogs
    │   └── main.dart
    ├── test/
    ├── web/
    └── pubspec.yaml
```

---

## Prerequisites

- **Node.js** v18+ (tested with v24.x) and **npm**
- **MongoDB** Community Server 7.x / 8.x running locally (or MongoDB Atlas URI)
- **Flutter SDK** (3.x+ with Web/Chrome enabled)

---

## Setup & Running Instructions

### 1. MongoDB Setup

Start MongoDB locally on default port `27017`. On Windows, either start the MongoDB service (in an Administrator terminal) or run `mongod`:

```powershell
# Option A (Admin PowerShell)
Start-Service MongoDB

# Option B (User-level local data folder)
mkdir C:\mongodb-data -Force
& "C:\Program Files\MongoDB\Server\8.0\bin\mongod.exe" --dbpath C:\mongodb-data --port 27017
```

### 2. Backend Installation & Seeding

```bash
cd loagma_backend
npm install
cp .env.example .env
npm run seed
npm run dev
```

The API server runs at `http://localhost:5000`.

### 3. Environment Variables (`loagma_backend/.env`)

| Variable | Description | Default |
|---|---|---|
| `PORT` | Backend HTTP port | `5000` |
| `NODE_ENV` | `development` or `production` | `development` |
| `MONGODB_URI` | MongoDB connection string | `mongodb://127.0.0.1:27017/loagma_hiring` |
| `CLIENT_URL` | Allowed CORS origin | `http://localhost:8080` |
| `ADMIN_ID` | Predefined demo admin ObjectId | `670000000000000000000001` |
| `MAX_FILE_SIZE_MB` | Resume upload size limit (MB) | `5` |

### 4. Seed Data Summary

Running `npm run seed` is idempotent and creates:
- **1** Demo Admin (`Arnav Mehta — Hiring Lead`)
- **3** Job Positions (`Founding Engineer`, `Flutter Developer`, `Business Development Executive`)
- **12** Fictional Applicants
- **14** Applications (demonstrating multi-job applications per candidate and all pipeline stages)
- **38** Stage History records + **12** Internal Notes + **14** sample PDF resumes in `uploads/`

### 5. Flutter Web Setup & Run

```bash
cd loagma_admin
flutter pub get
flutter run -d chrome --web-port 8080
```

To point Flutter Web to a custom backend URL:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=https://api.example.com/api
```

---

## API Documentation Summary

All endpoints live under `/api` (see [`loagma_backend/README.md`](loagma_backend/README.md) for payload examples):

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/api/health` | API & MongoDB health check |
| `GET` | `/api/admin` | Active demo admin profile |
| `GET` | `/api/dashboard/stats` | Aggregated funnel metrics & recent applications |
| `GET` | `/api/jobs` | List jobs with application counts |
| `POST` | `/api/jobs` | Create job with custom hiring stages |
| `GET` | `/api/jobs/:id` | Get single job details |
| `PUT` | `/api/jobs/:id` | Update job details, status, or stages |
| `DELETE` | `/api/jobs/:id` | Delete job (blocked with `409` if applications exist) |
| `POST` | `/api/applications` | Submit application (`multipart/form-data` with `resume`) |
| `GET` | `/api/applications` | Search, filter (`status`, `jobId`, `tag`), sort, and paginate |
| `GET` | `/api/applications/:id` | Candidate profile with populated `applicant`, `job`, `history`, `notes` |
| `PATCH` | `/api/applications/:id/status` | Transition candidate stage & record `ApplicationHistory` |
| `PATCH` | `/api/applications/:id/tags` | Update candidate tags |
| `GET` | `/api/applications/:id/notes` | List internal notes |
| `POST` | `/api/applications/:id/notes` | Add private internal note |
| `GET` | `/api/applications/:id/resume` | Inline PDF preview or file download (`?download=true`) |
| `DELETE` | `/api/applications/:id` | Delete application, history, notes, and uploaded resume |

---

## Key Technical Decisions

1. **Separated `Applicant` and `Application` Collections**: Prevents duplicating candidate identity across multiple role applications while enforcing a unique `(applicantId, jobId)` compound index to block duplicate submissions for the same job.
2. **Job-Specific Stage Validation**: Rather than hardcoding one global enum on `Application`, stages live on each `Job` document. Status transitions are validated dynamically against the target job's `stages` array, enabling engineering roles and sales roles to follow distinct workflows cleanly.
3. **Resumes Stored Outside MongoDB**: Files are saved on disk with randomized names and served through a validated backend endpoint (`GET /api/applications/:id/resume`) instead of storing binary blobs in BSON documents or exposing raw `uploads/` directories.

---

## Known Limitations

- **No Authentication / RBAC**: Omitted intentionally per assignment guidelines; admin routes are open for local demo review and should not be exposed publicly without JWT/session auth.
- **Local Disk Storage**: Resumes are stored in local `loagma_backend/uploads/`; multi-instance cloud deployments should migrate storage to S3/GCS with signed URLs.
- **Simulated Email Notifications**: Stage transitions and confirmations log simulated email messages to the server console instead of integrating an external email provider.
- **DOC/DOCX Browser Preview**: Browsers render PDFs natively inside the preview modal; `.doc`/`.docx` resumes provide direct download instead of inline preview.
