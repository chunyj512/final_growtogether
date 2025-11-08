/**
 * 오버라이드 및 동적 규칙 적용
 */

import {timeToMin} from './time';

export interface Slot {
  slot?: string;
  time?: string;
  activity: string;
  tags?: string[];
  weight?: number;
  [key: string]: any;
}

export interface Override {
  when: {
    time?: string;
    ifTagsAny?: string[];
  };
  action: 'replace_or_insert' | 'insert';
  item: {
    time: string;
    activity: string;
    tags?: string[];
    tip?: string;
  };
}

export interface DynamicRule {
  if: string;
  then: string;
}

export interface Context {
  eveningWindowShort?: boolean;
  weatherBad?: boolean;
  [key: string]: any;
}

export function applyOverrides(
  slots: Slot[],
  overrides: Override[],
  context: Context
): Slot[] {
  if (!overrides || overrides.length === 0) {
    return sortSlotsByTime(slots);
  }

  const result: Slot[] = slots.map((s) => ({
    ...s,
    tags: s.tags || [],
    __source: s.__source || 'template',
  }));
  const inserted = new Set<string>();

  for (const override of overrides) {
    const {when, action, item} = override;
    if (!when || !item) continue;

    // when.time 조건: 해당 시간 범위에 기존 슬롯이 있는지 확인
    if (when.time) {
      const [startTime, endTime] = when.time.split('~').map(s => s.trim());
      if (startTime && endTime) {
        const startMin = timeToMin(startTime);
        const endMin = timeToMin(endTime);
        const hasSlotInRange = result.some((s) => {
          const sTime = s.slot || s.time || '12:00';
          const sMin = timeToMin(sTime);
          return sMin >= startMin && sMin <= endMin;
        });
        if (!hasSlotInRange) continue;
      }
    }

    // when.ifTagsAny 조건: 해당 태그를 가진 슬롯이 있는지 확인
    if (when.ifTagsAny && when.ifTagsAny.length > 0) {
      const slotHasTag = result.some((s) =>
        (s.tags || []).some((t) => when.ifTagsAny!.includes(t))
      );
      if (!slotHasTag) continue;
    }

    if (action === 'replace_or_insert') {
      const [startTime, endTime] = (when.time || '').split('~').map(s => s.trim());
      if (startTime && endTime) {
        const startMin = timeToMin(startTime);
        const endMin = timeToMin(endTime);
        
        const idx = result.findIndex((s) => {
          const sTime = s.slot || s.time || '12:00';
          const sMin = timeToMin(sTime);
          return sMin >= startMin && sMin <= endMin;
        });

        if (idx >= 0) {
          result[idx] = {...item, tags: item.tags || [], __source: 'package'};
        } else if (!inserted.has(item.time)) {
          result.push({...item, tags: item.tags || [], __source: 'package'});
          inserted.add(item.time);
        }
      }
    } else if (action === 'insert' && !inserted.has(item.time)) {
      result.push({...item, tags: item.tags || [], __source: 'package'});
      inserted.add(item.time);
    }
  }

  return result.sort((a, b) => {
    const aPriority = a.__source === 'package' ? 0 : 1;
    const bPriority = b.__source === 'package' ? 0 : 1;
    if (aPriority !== bPriority) return aPriority - bPriority;

    const aTime = a.slot || a.time || '00:00';
    const bTime = b.slot || b.time || '00:00';
    return timeToMin(aTime) - timeToMin(bTime);
  });
}

export function applyDynamicRules(
  slots: Slot[],
  rules: DynamicRule[],
  context: Context
): Slot[] {
  if (!rules || rules.length === 0) return slots;
  console.debug(`[applyDynamicRules] ${rules.length}개 규칙 적용 (골격만)`);
  return slots;
}

function sortSlotsByTime(slots: Slot[]): Slot[] {
  return slots.sort((a, b) => {
    const aTime = a.slot || a.time || '00:00';
    const bTime = b.slot || b.time || '00:00';
    return timeToMin(aTime) - timeToMin(bTime);
  });
}

