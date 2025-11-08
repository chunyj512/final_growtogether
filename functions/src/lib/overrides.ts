/**
 * 오버라이드 및 동적 규칙 적용 (Template → Tag Pool 구조)
 */

import {PackageOverride, Slot} from '../types.js';
import {within} from './time.js';

export function applyOverrides(slots: Slot[], overrides: PackageOverride[]) {
  for (const ov of overrides) {
    const {when, item, action} = ov;
    
    for (const slot of slots) {
      const timeOk = when.time ? within(slot.time, when.time) : true;
      const tagOk =
        when.ifTagsAny ? when.ifTagsAny.some(t => slot.tags.includes(t)) : true;

      if (timeOk && tagOk) {
        if (action === 'replace_or_insert') {
          slot.activity = item.activity;
          slot.tags = item.tags;
          slot.tip = item.tip;
          slot.__source = 'package';
        } else if (action === 'insert') {
          if (!slot.activity) {
            slot.activity = item.activity;
            slot.tags = item.tags;
            slot.tip = item.tip;
            slot.__source = 'package';
          }
        }
      }
    }
  }
}

export function fillFallbacks(
  slots: Slot[],
  fallbackActivities: Record<string, Array<{ activity: string; tip?: string }>>
) {
  for (const slot of slots) {
    if (slot.activity) continue;
    
    for (const tag of slot.tags) {
      const list = fallbackActivities[tag];
      if (list && list.length) {
        const pick = list[Math.floor(Math.random() * list.length)];
        slot.activity = pick.activity;
        slot.tip = pick.tip;
        slot.__source = 'template';
        break;
      }
    }
  }
}
