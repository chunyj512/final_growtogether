// 패키지 v2 스키마 (9개)
// 각 팩은 packages/ 디렉토리의 개별 파일로 관리됩니다.

const montessori = require('./packages/montessori');
const attachment = require('./packages/attachment');
const autonomy = require('./packages/autonomy');
const workingParent = require('./packages/working_parent');
const workingMomDad = require('./packages/working_mom_dad');
const grandparents = require('./packages/grandparents');
const pickyEating = require('./packages/picky_eating');
const separationAnxiety = require('./packages/separation_anxiety');
const developmentDelay = require('./packages/development_delay');

const packages = [
  montessori,
  attachment,
  autonomy,
  workingParent,
  workingMomDad,
  grandparents,
  pickyEating,
  separationAnxiety,
  developmentDelay,
];

module.exports = packages;
