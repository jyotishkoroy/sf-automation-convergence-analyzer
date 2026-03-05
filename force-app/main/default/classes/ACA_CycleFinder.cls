public class ACA_CycleFinder {
  public class CyclePath { public List<String> nodeIds = new List<String>(); }

  public static List<CyclePath> findCycles(List<ACA_Graph.Edge> edges, Set<String> nodeIds) {
    Map<String, Set<String>> adj = new Map<String, Set<String>>();
    for (String id : nodeIds) adj.put(id, new Set<String>());
    for (ACA_Graph.Edge e : edges) {
      if (!adj.containsKey(e.fromId)) adj.put(e.fromId, new Set<String>());
      adj.get(e.fromId).add(e.toId);
    }

    Set<String> visiting = new Set<String>();
    Set<String> visited = new Set<String>();
    List<String> stack = new List<String>();
    List<CyclePath> cycles = new List<CyclePath>();
    Set<String> fingerprints = new Set<String>();

    for (String start : nodeIds) if (!visited.contains(start)) dfs(start, adj, visiting, visited, stack, cycles, fingerprints);
    return cycles;
  }

  private static void dfs(String u, Map<String, Set<String>> adj, Set<String> visiting, Set<String> visited,
                          List<String> stack, List<CyclePath> cycles, Set<String> fingerprints) {
    visiting.add(u);
    stack.add(u);

    for (String v : adj.get(u)) {
      if (visiting.contains(v)) {
        Integer idx = stack.indexOf(v);
        if (idx >= 0) {
          List<String> cyc = stack.subList(idx, stack.size());
          String fp = fingerprint(cyc);
          if (!fingerprints.contains(fp)) {
            fingerprints.add(fp);
            CyclePath cp = new CyclePath();
            cp.nodeIds.addAll(cyc);
            cycles.add(cp);
          }
        }
      } else if (!visited.contains(v)) {
        dfs(v, adj, visiting, visited, stack, cycles, fingerprints);
      }
    }

    stack.remove(stack.size()-1);
    visiting.remove(u);
    visited.add(u);
  }

  private static String fingerprint(List<String> cyc) {
    Integer n = cyc.size();
    if (n == 0) return '';
    List<String> best = null;
    for (Integer shift = 0; shift < n; shift++) {
      List<String> rot = new List<String>();
      for (Integer i = 0; i < n; i++) rot.add(cyc[(i+shift)%n]);
      if (best == null || String.join(rot,'|').compareTo(String.join(best,'|')) < 0) best = rot;
    }
    return String.join(best,'|');
  }
}
