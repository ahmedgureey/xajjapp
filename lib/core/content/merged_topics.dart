/// Guidance topics merged into a fuller one on the same subject (owner's
/// request: no subject explained on two pages).
///
/// The short topic keeps its card in its own list, but opens the full
/// topic's page. Its record is not deleted: its warnings are shown on the
/// full page, and its title and text still find that page in Search.
const Map<String, String> mergedTopics = {
  'sc_menstruation': 'women_menstruation',
  'sc_postpartum': 'women_postpartum',
  'fid_intimacy': 'proh_intimacy',
};

/// The bookmark key that now stands for [key].
String mergedBookmarkKey(String key) {
  const String prefix = 'topic:';
  if (!key.startsWith(prefix)) return key;
  final String? target = mergedTopics[key.substring(prefix.length)];
  return target == null ? key : '$prefix$target';
}
