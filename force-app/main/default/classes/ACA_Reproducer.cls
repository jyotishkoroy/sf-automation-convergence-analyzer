public class ACA_Reproducer {
  public static String suggest(String objectApiName, List<String> unitNames, Set<String> fields) {
    List<String> f = new List<String>(); f.addAll(fields); f.sort();
    String units = String.join(unitNames, ' -> ');
    return 'Potential feedback loop on ' + objectApiName + '.\n'
      + 'Cycle: ' + units + '\n'
      + 'Fields in cycle: ' + String.join(f, ', ') + '\n\n'
      + 'Minimal reproducer idea:\n'
      + '1) Pick a test record (sandbox/scratch).\n'
      + '2) Update one cycle field to a boundary value.\n'
      + '3) Observe whether other cycle fields change.\n'
      + '4) Repeat until stable or toggling is observed.\n';
  }
}
