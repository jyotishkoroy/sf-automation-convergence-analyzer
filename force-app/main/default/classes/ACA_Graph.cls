public class ACA_Graph {
  public class Node { public String id; public Set<String> reads = new Set<String>(); public Set<String> writes = new Set<String>(); }
  public class Edge { public String fromId; public String toId; public Set<String> fields = new Set<String>(); }

  public static List<Edge> buildEdges(List<Node> nodes) {
    List<Edge> edges = new List<Edge>();
    for (Node a : nodes) {
      for (Node b : nodes) {
        if (a.id == b.id) continue;
        Set<String> inter = new Set<String>();
        inter.addAll(a.writes);
        inter.retainAll(b.reads);
        if (!inter.isEmpty()) {
          Edge e = new Edge();
          e.fromId = a.id; e.toId = b.id; e.fields = inter;
          edges.add(e);
        }
      }
    }
    return edges;
  }
}
