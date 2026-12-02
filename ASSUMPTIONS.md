# Assumptions & Design Decisions — Loagma Hiring Management System

This document captures all engineering assumptions, product priorities, and architectural trade-offs made while building the Loagma Hiring Management System. It is updated continuously across each development phase.

---

## 1. Candidate Identity & Data Modeling

- **Normalized Candidate vs. Application Split**: Candidates (`Applicant`) and submissions (`Application`) are stored in separate MongoDB collections.
  - **Why**: The public portal captures `name`, `email`, `phone`, `resume`, `coverLetter`, and `jobId`. A real candidate can apply to multiple open roles at Loagma over time (e.g., Founding Engineer and Flutter Developer). Keeping `Applicant` unique by normalized lowercase `email` avoids duplicating candidate contact records and lets the team view/manage multiple applications from one person cleanly.
- **Contact Refresh on Re-application**: If an existing applicant (matched by normalized lowercase `email`) applies to a *different* job, their `name` and `phone` are updated to the latest submitted values while preserving their single `Applicant` `_id`.
- **Single Admin Model Without Auth**: Because login/signup is explicitly out of scope, a single predefined demo admin (`Arnav Mehta`, `Hiring Lead`, configured via `ADMIN_ID`) is seeded and used automatically as the author (`changedBy` / `adminId`) on stage changes and internal notes.

## 2. Duplicate Application Policy

- **One Application Per Candidate Per Job**: A unique compound index `{ applicantId: 1, jobId: 1 }` prevents duplicate applications by the same candidate email for the same job position.
- **API Behavior**: Duplicate submissions return `409 Conflict` with a clear error message, and any uploaded temporary resume file from that rejected request is immediately cleaned up from disk.

## 3. Hiring Stages & Job-Specific Pipelines

- **Default Pipeline**: New jobs default to `["Applied", "Reviewing", "Shortlisted", "Interview", "Hired", "Rejected"]`.
- **Job-Specific Stages**: Different departments need different pipelines (e.g., `Flutter Developer` includes `"Portfolio & Code Review"`, while `Business Development Executive` includes `"Sales Pitch"`).
- **Stage Transition Rules**:
  - Every `PATCH /api/applications/:id/status` call validates that the target stage exists in `job.stages` for that specific application's job.
  - Transitioning to the same stage is rejected as a no-op (`400 Bad Request`) so history logs remain meaningful.
  - When editing a job's stages via `PUT /api/jobs/:id`, the backend blocks removing any stage currently assigned to existing applications for that job.
  - Every valid stage change appends an immutable `ApplicationHistory` record containing `fromStatus`, `toStatus`, `changedBy`, optional `note`, and `createdAt`.
- **Initial Stage**: When a new application is submitted, its initial status is set to the first stage configured on the target job (typically `"Applied"`), and an initial `ApplicationHistory` record (`fromStatus: null -> toStatus: "Applied"`) is recorded.

## 4. Resume Upload, Storage & Preview

- **Accepted Formats**: Only `.pdf`, `.doc`, and `.docx` files are accepted, validated by both file extension and MIME type.
- **Maximum File Size**: Set to **5 MB** (`MAX_FILE_SIZE_MB=5`) via Multer limits.
- **Local Disk Storage Outside MongoDB**: Files are stored in `loagma_backend/uploads/` using randomized safe filenames (`timestamp-randomhex.ext`). Original filenames are never trusted for filesystem paths and are stored only as metadata (`resumeOriginalName`) for display/download headers.
- **Preview vs. Download**:
  - `GET /api/applications/:id/resume` serves PDFs with `Content-Disposition: inline` for browser preview and serves DOC/DOCX (or `?download=true`) with `Content-Disposition: attachment` because browsers cannot natively render `.doc`/`.docx` files inline.

## 5. Internal Notes & Tagging

- **Internal Only**: `Note` documents belong to a specific `Application` and `Admin`. They are strictly internal to the hiring team and never exposed on public intake endpoints.
- **Application Tags**: Applications support lightweight string tags (e.g., `"Backend"`, `"Flutter Web"`, `"High Priority"`) so hiring managers can tag and filter candidates quickly—directly supporting one of Loagma's suggested workflows.

## 6. Deletion Behavior

- **Jobs with Existing Applications**: `DELETE /api/jobs/:id` prevents deleting a job that already has applications (`409 Conflict`) to avoid orphaning candidate history. Hiring teams should deactivate (`isActive: false`) closed jobs instead.
- **Applications**: `DELETE /api/applications/:id` cascades cleanly, removing the application, its `ApplicationHistory` entries, its `Note` entries, and its uploaded resume file from `uploads/`.

## 7. Explicit Exclusions (Per Assignment Scope)

- **No Login / Signup / Production Auth**: Admin endpoints are intentionally unprotected for local/demo review and are **not production-ready** without JWT/session auth and RBAC.
- **No Real Email Delivery**: Stage transitions and application confirmations log simulated email notifications to the backend console (`[Email Simulation] ...`) rather than sending real SMTP/API emails.
- **No Cloud Storage / Production Deployment**: Configured for local MongoDB + local disk storage + local Flutter Web execution.
- **No Automated Test Suite**: Verified manually via API `curl`/Node fetch requests and end-to-end Flutter Web dashboard walkthroughs as specified.

## 8. Frontend & Flutter Web Assumptions

- **Configurable API Endpoint**: `AppConfig.apiBaseUrl` defaults to `http://localhost:5000/api` for local development and can be overridden at build/run time with `--dart-define=API_BASE_URL=...`.
- **Responsive Breakpoints**: Desktop (`>= 1024px`) shows a persistent dark-navy sidebar and multi-column data tables/profiles; tablet and mobile (`< 1024px` / `< 760px`) switch to a slide-out navigation drawer and stacked candidate cards so tables remain usable without awkward horizontal cramping.
- **Public Form Testing Inside Admin**: A *"New Application"* dialog is included in the Applications screen to simulate public careers portal submissions (including real PDF/DOC/DOCX file selection) directly during local review.

