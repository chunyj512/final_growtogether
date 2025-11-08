/**
 * 가중치 및 배열 병합 유틸리티
 */

export function mergeMultiply<T extends Record<string, number>>(
  objs: Array<Record<string, number>>
): Record<string, number> {
  const result: Record<string, number> = {};
  
  for (const obj of objs) {
    for (const [key, value] of Object.entries(obj)) {
      result[key] = (result[key] ?? 1.0) * value;
    }
  }
  
  return result;
}

export function union<T>(arrA: T[], arrB: T[]): T[] {
  return [...new Set([...arrA, ...arrB])];
}

