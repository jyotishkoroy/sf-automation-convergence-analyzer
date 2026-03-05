public class ACA_Errors {
  public class AcaException extends Exception {}
  public class ConfigException extends AcaException {}
  public class ToolingException extends AcaException {}
  public class ValidationException extends AcaException {}
}
