import { Router } from 'express';
import { resumeUpload } from '../config/multer.js';
import * as applicationController from '../controllers/applicationController.js';
import { publicApplicationLimiter } from '../middleware/rateLimiter.js';
import { validateRequest } from '../middleware/validateRequest.js';
import {
  applicationIdParamValidator,
  createApplicationValidator,
  createNoteValidator,
  listApplicationsValidator,
  updateStatusValidator,
  updateTagsValidator,
} from '../validators/applicationValidator.js';

const router = Router();

router.post(
  '/',
  publicApplicationLimiter,
  resumeUpload.single('resume'),
  createApplicationValidator,
  validateRequest,
  applicationController.createApplication
);

router.get(
  '/',
  listApplicationsValidator,
  validateRequest,
  applicationController.listApplications
);

router.get(
  '/:id',
  applicationIdParamValidator,
  validateRequest,
  applicationController.getApplicationById
);

router.patch(
  '/:id/status',
  updateStatusValidator,
  validateRequest,
  applicationController.updateApplicationStatus
);

router.patch(
  '/:id/tags',
  updateTagsValidator,
  validateRequest,
  applicationController.updateApplicationTags
);

router.get(
  '/:id/notes',
  applicationIdParamValidator,
  validateRequest,
  applicationController.listApplicationNotes
);

router.post(
  '/:id/notes',
  createNoteValidator,
  validateRequest,
  applicationController.addApplicationNote
);

router.get(
  '/:id/resume',
  applicationIdParamValidator,
  validateRequest,
  applicationController.downloadApplicationResume
);

router.delete(
  '/:id',
  applicationIdParamValidator,
  validateRequest,
  applicationController.deleteApplication
);

export default router;
