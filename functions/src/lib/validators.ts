import {TemplateV2} from '../types.js';

export function assertTemplateV2(t: any): asserts t is TemplateV2 {
  if (!t || t.schemaVersion !== 2) throw new Error('Invalid schemaVersion');
  if (!Array.isArray(t.timeBlocks)) throw new Error('timeBlocks missing');
  if (typeof t.fallbackActivities !== 'object') throw new Error('fallbackActivities missing');
}

