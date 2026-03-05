public class ACA_Json {
  public static String stringify(Object o) { return JSON.serialize(o); }
  public static String pretty(Object o) { return JSON.serializePretty(o); }
}
