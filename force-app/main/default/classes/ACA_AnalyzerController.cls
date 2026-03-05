public with sharing class ACA_AnalyzerController {
  @AuraEnabled
  public static ACA_EffectModel.Result analyze(String objectApiName) {
    return new ACA_Analyzer().analyze(objectApiName);
  }

  @AuraEnabled(cacheable=true)
  public static List<String> listSObjects() {
    List<String> out = new List<String>();
    for (String k : Schema.getGlobalDescribe().keySet()) out.add(k);
    out.sort();
    return out;
  }

  @AuraEnabled(cacheable=true)
  public static List<ACA_Run__c> recentRuns(Integer limitSize) {
    return ACA_RunService.listRecent(limitSize);
  }
}
