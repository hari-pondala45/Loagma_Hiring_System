# Demo Video Script (2–3 Minutes) — Loagma Hiring Management System

**Target Duration**: ~2 minutes 30 seconds  
**Format**: Screen recording (Loom / Zoom / OBS) with backend + Flutter Web running locally.

---

## Suggested Screen-Recording Sequence

1. **0:00 – 0:35 — Project Overview & Key Features**
   - *On screen*: Open the **Hiring Overview** Dashboard in Chrome (`http://localhost:8080`).
   - *Narration*:
     > "Hi Arnav and Loagma team! I built the **Loagma Hiring Management System**, a full-stack ATS back-office built with Node.js, Express, MongoDB, and Flutter Web. It sits behind Loagma's public careers form and gives the hiring team real-time funnel analytics, full-text candidate search and filtering by job, stage, and tags, job-specific hiring pipelines, inline PDF resume preview, chronological stage history, and private internal team notes."
   - *Click path*: Briefly hover over the KPI cards and charts (`Applications by Job Role` and `Stage Distribution`), then click **Applications** in the sidebar.

2. **0:35 – 1:35 — Live Product Walkthrough + Technical Decision**
   - *On screen*: Filter/search in **Applications**, open **Aarav Sharma** or **Diya Nair**, show resume preview, change a hiring stage with a note, add an internal note, and show **Jobs & Pipelines**.
   - *Narration (Technical Decision)*:
     > "One key technical decision I made was separating **Applicants** and **Applications** into distinct MongoDB collections instead of embedding candidate details inside every application. Because a candidate can apply to multiple roles—for example, *Founding Engineer* and *Flutter Developer*—normalizing `Applicant` by lowercase email keeps a single source of truth for candidate identity while a compound unique index on `(applicantId, jobId)` prevents duplicate submissions to the same role. Similarly, hiring stages live on each `Job` document rather than a single global enum, so software roles can have *Portfolio & Code Review* while sales roles have *Sales Pitch*, and every transition validates against that job's pipeline and appends an immutable `ApplicationHistory` record."

3. **1:35 – 2:30 — One Improvement With More Time & Wrap-Up**
   - *On screen*: Return to the **Hiring Overview** dashboard showing the updated counts after the stage change.
   - *Narration (Future Improvement)*:
     > "With more time, the first improvement I'd ship for production is **end-to-end security and cloud infrastructure**: adding JWT/SSO authentication with role-based access control for hiring managers vs. interviewers, moving local resume uploads to private S3/GCS buckets served via short-lived signed URLs, and wiring an asynchronous job queue for real candidate email notifications whenever a stage changes. Thanks for reviewing my submission—everything is documented in `README.md` and `ASSUMPTIONS.md`."
