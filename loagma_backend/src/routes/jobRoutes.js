import { Router } from 'express';
import * as jobController from '../controllers/jobController.js';
import { validateRequest } from '../middleware/validateRequest.js';
import {
  createJobValidator,
  jobIdParamValidator,
  updateJobValidator,
} from '../validators/jobValidator.js';

const router = Router();

router.post(
  '/',
  createJobValidator,
  validateRequest,
  jobController.createJob
);

router.get('/', jobController.listJobs);

router.get(
  '/:id',
  jobIdParamValidator,
  validateRequest,
  jobController.getJobById
);

router.put(
  '/:id',
  updateJobValidator,
  validateRequest,
  jobController.updateJob
);

router.delete(
  '/:id',
  jobIdParamValidator,
  validateRequest,
  jobController.deleteJob
);

export default router;
