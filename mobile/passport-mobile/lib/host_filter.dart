
List<dynamic> selectHosts(List? hosts, bool Function(String h) predicate) => hosts?.where((h) => predicate(h)).toList() ?? [];

