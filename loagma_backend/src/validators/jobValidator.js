import { body, param } from 'express-validator';

const VALID_EMPLOYMENT_TYPES = ['Full-time', 'Part-time', 'Contract', 'Internship'];

export const jobIdParamValidator = [
  param('id').isMongoId().withMessage('Invalid job ID format'),
];

export const createJobValidator = [
  body('title')
    .trim()
    .notEmpty()
    .withMessage('Job title is required')
    .isLength({ min: 2, max: 140 })
    .withMessage('Job title must be between 2 and 140 characters'),
  body('department')
    .optional()
    .trim()
    .isLength({ max: 100 })
    .withMessage('Department cannot exceed 100 characters'),
  body('description')
    .optional()
    .trim()
    .isLength({ max: 5000 })
    .withMessage('Description cannot exceed 5000 characters'),
  body('employmentType')
    .optional()
    .isIn(VALID_EMPLOYMENT_TYPES)
    .withMessage(`Employment type must be one of: ${VALID_EMPLOYMENT_TYPES.join(', ')}`),
  body('location')
    .optional()
    .trim()
    .isLength({ max: 120 })
    .withMessage('Location cannot exceed 120 characters'),
  body('isActive')
    .optional()
    .isBoolean()
    .withMessage('isActive must be a boolean'),
  body('stages')
    .optional()
    .isArray({ min: 2 })
    .withMessage('Stages must be an array with at least 2 hiring stages'),
  body('stages.*')
    .optional()
    .isString()
    .trim()
    .notEmpty()
    .withMessage('Each hiring stage must be a non-empty string'),
];

export const updateJobValidator = [
  param('id').isMongoId().withMessage('Invalid job ID format'),
  body('title')
    .optional()
    .trim()
    .notEmpty()
    .withMessage('Job title cannot be empty')
    .isLength({ min: 2, max: 140 })
    .withMessage('Job title must be between 2 and 140 characters'),
  body('department')
    .optional()
    .trim()
    .isLength({ max: 100 })
    .withMessage('Department cannot exceed 100 characters'),
  body('description')
    .optional()
    .trim()
    .isLength({ max: 5000 })
    .withMessage('Description cannot exceed 5000 characters'),
  body('employmentType')
    .optional()
    .isIn(VALID_EMPLOYMENT_TYPES)
    .withMessage(`Employment type must be one of: ${VALID_EMPLOYMENT_TYPES.join(', ')}`),
  body('location')
    .optional()
    .trim()
    .isLength({ max: 120 })
    .withMessage('Location cannot exceed 120 characters'),
  body('isActive')
    .optional()
    .isBoolean()
    .withMessage('isActive must be a boolean'),
  body('stages')
    .optional()
    .isArray({ min: 2 })
    .withMessage('Stages must be an array with at least 2 hiring stages'),
  body('stages.*')
    .optional()
    .isString()
    .trim()
    .notEmpty()
    .withMessage('Each hiring stage must be a non-empty string'),
];
