public with sharing class ACA_ToolingClient {
  private static final String API_VERSION = '60.0';

  public class ToolingQueryResult {
    public List<Map<String, Object>> records = new List<Map<String, Object>>();
  }

  public virtual ToolingQueryResult query(String soql) {
    if (String.isBlank(soql)) throw new ACA_Errors.ValidationException('SOQL required.');
    String base = URL.getOrgDomainUrl().toExternalForm();
    String endpoint = base + '/services/data/v' + API_VERSION + '/tooling/query/?q=' + EncodingUtil.urlEncode(soql, 'UTF-8');

    HttpRequest req = new HttpRequest();
    req.setEndpoint(endpoint);
    req.setMethod('GET');
    req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
    req.setHeader('Accept', 'application/json');

    HttpResponse res = new Http().send(req);
    if (res.getStatusCode() < 200 || res.getStatusCode() >= 300) {
      throw new ACA_Errors.ToolingException('Tooling query failed (' + res.getStatusCode() + '): ' + res.getBody());
    }

    Map<String,Object> payload = (Map<String,Object>) JSON.deserializeUntyped(res.getBody());
    ToolingQueryResult out = new ToolingQueryResult();
    if (payload.containsKey('records')) {
      for (Object r : (List<Object>) payload.get('records')) out.records.add((Map<String,Object>) r);
    }
    return out;
  }

  public virtual Map<String, Object> getSObject(String sobjectName, Id id) {
    String base = URL.getOrgDomainUrl().toExternalForm();
    String endpoint = base + '/services/data/v' + API_VERSION + '/tooling/sobjects/' + sobjectName + '/' + String.valueOf(id);

    HttpRequest req = new HttpRequest();
    req.setEndpoint(endpoint);
    req.setMethod('GET');
    req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
    req.setHeader('Accept', 'application/json');

    HttpResponse res = new Http().send(req);
    if (res.getStatusCode() < 200 || res.getStatusCode() >= 300) {
      throw new ACA_Errors.ToolingException('Tooling fetch failed (' + res.getStatusCode() + '): ' + res.getBody());
    }
    return (Map<String,Object>) JSON.deserializeUntyped(res.getBody());
  }
}
