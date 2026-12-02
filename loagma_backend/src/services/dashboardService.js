import { Application } from '../models/Application.js';
import { Job } from '../models/Job.js';
import { serializeApplication } from './applicationService.js';

export async function getDashboardStats() {
  const [statusCounts, jobCounts, recentDocs, totalJobs, activeJobs] =
    await Promise.all([
      Application.aggregate([
        {
          $group: {
            _id: '$status',
            count: { $sum: 1 },
          },
        },
        { $sort: { count: -1, _id: 1 } },
      ]),
      Job.aggregate([
        {
          $lookup: {
            from: 'applications',
            localField: '_id',
            foreignField: 'jobId',
            as: 'applications',
          },
        },
        {
          $project: {
            jobId: '$_id',
            title: '$title',
            department: '$department',
            isActive: '$isActive',
            count: { $size: '$applications' },
          },
        },
        { $sort: { count: -1, title: 1 } },
      ]),
      Application.find()
        .sort({ createdAt: -1 })
        .limit(6)
        .populate('applicantId', 'name email phone')
        .populate('jobId', 'title department location stages'),
      Job.countDocuments(),
      Job.countDocuments({ isActive: true }),
    ]);

  const statusMap = new Map();
  let totalApplications = 0;

  for (const row of statusCounts) {
    statusMap.set(row._id, row.count);
    totalApplications += row.count;
  }

  return {
    totalApplications,
    newApplications: statusMap.get('Applied') || 0,
    reviewingApplications: statusMap.get('Reviewing') || 0,
    shortlistedApplications: statusMap.get('Shortlisted') || 0,
    interviewApplications: statusMap.get('Interview') || 0,
    hiredApplications: statusMap.get('Hired') || 0,
    rejectedApplications: statusMap.get('Rejected') || 0,
    totalJobs,
    activeJobs,
    statusBreakdown: statusCounts.map((item) => ({
      status: item._id,
      count: item.count,
    })),
    applicationsByJob: jobCounts.map((item) => ({
      jobId: item.jobId,
      title: item.title,
      department: item.department,
      isActive: item.isActive,
      count: item.count,
    })),
    recentApplications: recentDocs.map(serializeApplication),
  };
}
