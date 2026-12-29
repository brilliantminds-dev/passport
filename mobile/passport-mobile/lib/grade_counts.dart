Map<String, int> gradeCounts(List<String?> gradeCountsList) {
  var gradesResp = <String, int>{};
  if (gradeCountsList.isEmpty) return gradesResp;

  for (var grade in gradeCountsList) {
    if (grade == null) {
      gradesResp['unknown'] = (gradesResp['unknown'] ?? 0) + 1;
    } else {
      gradesResp[grade] = (gradesResp[grade] ?? 0) + 1;
    }
  }

  return gradesResp;
}

