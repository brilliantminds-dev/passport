
final regex = RegExp(
    r"^(?=.{1,253}$)(?:[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?\.)+[a-zA-Z]{2,63}$",
    caseSensitive: false);
late String host;
final ts = DateTime.now().toLocal().toString();
var fmtException = FormatException(
    '{"errorCode":"001",'
        '"ts":"$ts",'
        '"msg":"hostname is NULL | EMPTY | INVALID_FMT"}');

String normalizeHost(String? hostname){
  if (hostname == null) throw fmtException;
  if (hostname.isEmpty) throw fmtException;
  host = hostname!.trim().toLowerCase();

  if (!hasProperFormat(host)) throw fmtException;
  return host.toLowerCase();
}

bool hasProperFormat(String? hostname){
  if(regex.hasMatch(hostname!)) return true;
  return false;
}
