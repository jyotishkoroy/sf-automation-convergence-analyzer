public class ACA_EffectExtractor {
  private static final Pattern FLOW_READ = Pattern.compile('\\$Record(?:__Prior)?\\.([A-Za-z0-9_]+)');
  private static final Pattern FLOW_WRITE = Pattern.compile('assignToReference\\\"\\s*:\\s*\\\"\\$Record\\.([A-Za-z0-9_]+)\\\"');

  private static final Pattern TRIG_DOT_FIELD = Pattern.compile('\\.([A-Za-z0-9_]+)\\b');
  private static final Pattern TRIG_ASSIGN = Pattern.compile('\\.([A-Za-z0-9_]+)\\s*=');
  private static final Pattern TRIG_PUT = Pattern.compile("put\\(\\s*'([^']+)'\\s*,");

  public class Effect {
    public Set<String> reads = new Set<String>();
    public Set<String> writes = new Set<String>();
  }

  public static Effect fromFlowMetadataJson(String metadataJson) {
    Effect e = new Effect();
    if (String.isBlank(metadataJson)) return e;

    Matcher m = FLOW_READ.matcher(metadataJson);
    while (m.find()) e.reads.add(m.group(1));

    Matcher w = FLOW_WRITE.matcher(metadataJson);
    while (w.find()) e.writes.add(w.group(1));

    return e;
  }

  public static Effect fromTriggerBody(String objectApiName, String body) {
    Effect e = new Effect();
    if (String.isBlank(body) || String.isBlank(objectApiName)) return e;

    Schema.SObjectType sType = Schema.getGlobalDescribe().get(objectApiName);
    if (sType == null) return e;

    Map<String, Schema.SObjectField> fieldMap = sType.getDescribe().fields.getMap();

    Matcher a = TRIG_ASSIGN.matcher(body);
    while (a.find()) {
      String f = a.group(1);
      if (fieldMap.containsKey(f)) e.writes.add(f);
    }

    Matcher p = TRIG_PUT.matcher(body);
    while (p.find()) {
      String f = p.group(1);
      if (fieldMap.containsKey(f)) e.writes.add(f);
    }

    Matcher d = TRIG_DOT_FIELD.matcher(body);
    while (d.find()) {
      String f = d.group(1);
      if (!fieldMap.containsKey(f)) continue;
      if (!e.writes.contains(f)) e.reads.add(f);
    }

    for (String wf : e.writes) if (e.reads.contains(wf)) e.reads.remove(wf);
    return e;
  }
}
