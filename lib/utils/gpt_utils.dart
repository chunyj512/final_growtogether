List<String> extractRecommendedActions(String response) {
  // "추천 행동: ["...", "..."]" 형식 지원
  final regex = RegExp(r'추천\s*행동\s*:\s*\[(.*?)\]', caseSensitive: false);
  var match = regex.firstMatch(response);
  
  // "추천 행동:" 없이 ["..."] 형식만 있는 경우도 지원
  if (match == null) {
    final simpleRegex = RegExp(r'\[(.*?)\]');
    match = simpleRegex.firstMatch(response);
  }

  if (match != null) {
    final actionsText = match.group(1)!;
    return actionsText
        .split(',')
        .map((e) => e.replaceAll('"', '').replaceAll("'", '').trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
  return [];
}
