export type HHmm = `${number}${number}:${number}${number}`;

export interface TemplateV2 {
  schemaVersion: 2;
  ageMin: number;         // months
  ageMax: number;         // months
  rhythmType: 'active_morning' | 'balanced' | 'evening_gentle';
  timeBlocks: Array<{ time: HHmm; tags: string[] }>;
  fallbackActivities: Record<string, Array<{ activity: string; tip?: string }>>;
}

export interface Slot {
  time: HHmm;
  tags: string[];
  activity: string | null;
  tip?: string;
  __source: 'template' | 'package';
}

export type OverrideAction = 'insert' | 'replace_or_insert';

export interface PackageOverride {
  when: {
    time?: `${HHmm}~${HHmm}`;
    ifTagsAny?: string[];
  };
  action: OverrideAction;
  item: {
    time?: HHmm;      // optional, 기록용(표시), 매칭은 when.time이 담당
    activity: string;
    tags: string[];
    tip?: string;
  };
}

export interface PackageDoc {
  id: string;
  name: string;
  description?: string;
  overrides: PackageOverride[];
}

export interface ChildDoc {
  rhythmType?: TemplateV2['rhythmType'];
  ageInMonths?: number;
  ageMonth?: number;  // 기존 필드 호환성
  selectedPackages?: string[];
  sleepPattern?: string;
}

