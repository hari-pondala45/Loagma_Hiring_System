import { body, param, query } from 'express-validator';

export const createApplicationValidator = [
  body('name')
    .trim()
    .notEmpty()
    .withMessage('Candidate name is required')
    .isLength({ min: 2, max: 120 })
    .withMessage('Name must be between 2 and 120 characters'),
  body('email')
    .trim()
    .notEmpty()
    .withMessage('Candidate email is required')
    .isEmail()
    .withMessage('Please provide a valid email address')
    .normalizeEmail(),
  body('phone')
    .trim()
    .notEmpty()
    .withMessage('Phone number is required')
    .isLength({ min: 7, max: 30 })
    .withMessage('Phone number must be between 7 and 30 characters'),
  body('jobId')
    .trim()
    .notEmpty()
    .withMessage('Job ID is required')
    .isMongoId()
    .withMessage('Invalid job ID format'),
  body('coverLetter')
    .optional({ nullable: true })
    .isString()
    .withMessage('Cover letter must be text')
    .isLength({ max: 8000 })
    .withMessage('Cover letter cannot exceed 8000 characters'),
  body('tags')
    .optional()
    .custom((value) => {
      if (Array.isArray(value)) return true;
      if (typeof value === 'string') return true;
      throw new Error('Tags must be an array or comma-separated string');
    }),
];

export const applicationIdParamValidator = [
  param('id').isMongoId().withMessage('Invalid application ID format'),
];

export const listApplicationsValidator = [
  query('page')
    .optional()
    .isInt({ min: 1 })
    .withMessage('Page must be a positive integer'),
  query('limit')
    .optional()
    .isInt({ min: 1, max: 100 })
    .withMessage('Limit must be between 1 and 100'),
  query('jobId')
    .optional({ values: 'falsy' })
    .isMongoId()
    .withMessage('Invalid jobId filter'),
  query('sortOrder')
    .optional()
    .isIn(['asc', 'desc'])
    .withMessage('sortOrder must be asc or desc'),
];

export const updateStatusValidator = [
  param('id').isMongoId().withMessage('Invalid application ID format'),
  body('status')
    .trim()
    .notEmpty()
    .withMessage('New status is required')
    .isLength({ max: 80 })
    .withMessage('Status cannot exceed 80 characters'),
  body('note')
    .optional({ nullable: true })
    .isString()
    .withMessage('Note must be text')
    .isLength({ max: 1000 })
    .withMessage('Transition note cannot exceed 1000 characters'),
  body('adminId')
    .optional({ values: 'falsy' })
    .isMongoId()
    .withMessage('Invalid adminId format'),
];

export const createNoteValidator = [
  param('id').isMongoId().withMessage('Invalid application ID format'),
  body('content')
    .trim()
    .notEmpty()
    .withMessage('Note content is required')
    .isLength({ min: 1, max: 2000 })
    .withMessage('Note content must be between 1 and 2000 characters'),
  body('adminId')
    .optional({ values: 'falsy' })
    .isMongoId()
    .withMessage('Invalid adminId format'),
];

export const updateTagsValidator = [
  param('id').isMongoId().withMessage('Invalid application ID format'),
  body('tags')
    .isArray()
    .withMessage('Tags must be an array of strings'),
  body('tags.*')
    .isString()
    .trim()
    .notEmpty()
    .withMessage('Each tag must be a non-empty string')
    .isLength({ max: 40 })
    .withMessage('Tag length cannot exceed 40 characters'),
];
