public class ACA_EffectModel {
  public class Unit {
    @AuraEnabled public String id;
    @AuraEnabled public String name;
    @AuraEnabled public String unitType; // FLOW/TRIGGER
    @AuraEnabled public String status;
    @AuraEnabled public List<String> reads;
    @AuraEnabled public List<String> writes;
    @AuraEnabled public String detail;
  }

  public class Edge {
    @AuraEnabled public String fromId;
    @AuraEnabled public String toId;
    @AuraEnabled public List<String> fields;
  }

  public class Cycle {
    @AuraEnabled public String cycleId;
    @AuraEnabled public List<String> pathUnitIds;
    @AuraEnabled public List<String> fieldsInCycle;
    @AuraEnabled public String risk;
    @AuraEnabled public String suggestedReproducer;
  }

  public class Result {
    @AuraEnabled public String objectApiName;
    @AuraEnabled public String verdict;
    @AuraEnabled public Integer unitCount;
    @AuraEnabled public Integer edgeCount;
    @AuraEnabled public Integer cycleCount;
    @AuraEnabled public List<Unit> units;
    @AuraEnabled public List<Edge> edges;
    @AuraEnabled public List<Cycle> cycles;
    @AuraEnabled public String notes;
  }
}
