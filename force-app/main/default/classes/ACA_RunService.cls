public with sharing class ACA_RunService {
  public static Id recordRun(String objectApiName, Boolean success, String summary, String resultJson, Datetime startedAt) {
    ACA_Run__c run = new ACA_Run__c();
    run.ObjectApiName__c = objectApiName;
    run.Status__c = success ? 'COMPLETED' : 'FAILED';
    run.StartedAt__c = startedAt;
    run.CompletedAt__c = System.now();
    run.RequestedBy__c = UserInfo.getUserId();
    run.Summary__c = summary;
    run.ResultJson__c = resultJson;
    insert run;
    return run.Id;
  }

  @AuraEnabled(cacheable=true)
  public static List<ACA_Run__c> listRecent(Integer limitSize) {
    if (limitSize == null || limitSize <= 0 || limitSize > 50) limitSize = 10;
    return [
      SELECT Id, Name, ObjectApiName__c, Status__c, StartedAt__c, CompletedAt__c, Summary__c
      FROM ACA_Run__c
      ORDER BY CreatedDate DESC
      LIMIT :limitSize
    ];
  }
}
