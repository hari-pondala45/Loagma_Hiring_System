# Loagma Hiring Management System — Backend API

Express.js + MongoDB (Mongoose) REST API powering the Loagma Applicant Tracking System (ATS) admin dashboard and public application intake.

## Tech Stack

- **Runtime**: Node.js (ES Modules)
- **Framework**: Express.js
- **Database**: MongoDB + Mongoose ODM
- **Validation**: express-validator
- **File Uploads**: Multer (disk storage outside MongoDB)
- **Security & Logging**: Helmet, CORS, Morgan, express-rate-limit

## Installation

```bash
cd loagma_backend
npm install
```

## Environment Setup

Copy `.env.example` to `.env`:

```bash
cp .env.example .env
```

Variables:

| Variable | Description | Default |
|---|---|---|
| `PORT` | HTTP server port | `5000` |
| `NODE_ENV` | Runtime mode (`development` / `production`) | `development` |
| `MONGODB_URI` | MongoDB connection string | `mongodb://127.0.0.1:27017/loagma_hiring` |
| `CLIENT_URL` | Allowed frontend origin | `http://localhost:8080` |
| `ADMIN_ID` | Predefined demo admin ObjectId | `670000000000000000000001` |
| `MAX_FILE_SIZE_MB` | Maximum resume upload size in MB | `5` |

## Database Setup & Seed

Ensure MongoDB is running locally on `127.0.0.1:27017` (or update `MONGODB_URI`), then run the idempotent seed script:

```bash
npm run seed
```

This creates:
- 1 Demo Admin (`Arnav Mehta`)
- 3 Job Positions (`Founding Engineer`, `Flutter Developer`, `Business Development Executive`)
- 12 Fictional Applicants
- 14 Applications across multiple stages with sample PDF resumes, history records, and internal notes

## Running the Backend

```bash
# Development (with nodemon)
npm run dev

# Production
npm start
```

## Security Note

> **Local / Demo Scope**: Authentication and login flows are intentionally omitted per assignment scope. Admin endpoints (`PATCH /status`, `POST /notes`, `POST/PUT/DELETE /jobs`, `DELETE /applications`) operate under a predefined demo admin (`ADMIN_ID`) and are **not production-secure** without JWT/session authentication and RBAC.

## API Endpoints

### Health & Admin
- `GET /api/health` — API & MongoDB health check
- `GET /api/admin` — Active demo admin profile

### Dashboard
- `GET /api/dashboard/stats` — Aggregated counts (`totalApplications`, stage counts, `applicationsByJob`, `recentApplications`)

### Jobs
- `POST /api/jobs` — Create a job position with custom hiring stages
- `GET /api/jobs` — List all jobs (`?isActive=true|false&search=...`) with `applicationCount`
- `GET /api/jobs/:id` — Get job details
- `PUT /api/jobs/:id` — Update job details, active status, or stages
- `DELETE /api/jobs/:id` — Delete job (blocked with `409` if applications exist)

### Applications
- `POST /api/applications` — Submit application (`multipart/form-data` with `resume`, `name`, `email`, `phone`, `jobId`, optional `coverLetter`, `tags`)
- `GET /api/applications` — List applications with `?search=&status=&jobId=&tag=&page=1&limit=10&sortOrder=desc`
- `GET /api/applications/:id` — Get full application details including populated `applicant`, `job`, `history`, and `notes`
- `PATCH /api/applications/:id/status` — Move application to a valid stage defined on its job and append `ApplicationHistory`
- `PATCH /api/applications/:id/tags` — Update application tags
- `GET /api/applications/:id/notes` — List internal notes
- `POST /api/applications/:id/notes` — Add an internal note
- `GET /api/applications/:id/resume` — Stream/preview PDF inline or download (`?download=true`)
- `DELETE /api/applications/:id` — Delete application, its notes/history, and uploaded resume file

### Example Requests & Responses

**Create Job (`POST /api/jobs`)**
```json
{
  "title": "Product Designer",
  "department": "Design",
  "employmentType": "Full-time",
  "location": "Remote",
  "stages": ["Applied", "Portfolio Review", "Shortlisted", "Interview", "Hired", "Rejected"]
}
```

**Update Application Status (`PATCH /api/applications/:id/status`)**
```json
{
  "status": "Shortlisted",
  "note": "Strong portfolio and clean architecture sample."
}
```

**Response Envelope**
```json
{
  "success": true,
  "message": "Applications fetched successfully",
  "data": [],
  "meta": {
    "pagination": {
      "total": 14,
      "page": 1,
      "limit": 10,
      "totalPages": 2
    }
  }
}
```
