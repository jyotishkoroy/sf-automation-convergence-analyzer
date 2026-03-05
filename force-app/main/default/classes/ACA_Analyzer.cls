public with sharing class ACA_Analyzer {
  @TestVisible private ACA_ToolingClient tooling;

  public ACA_Analyzer() { this.tooling = new ACA_ToolingClient(); }
  @TestVisible public ACA_Analyzer(ACA_ToolingClient c) { this.tooling = c; }

  public ACA_EffectModel.Result analyze(String objectApiName) {
    Datetime started = System.now();
    if (String.isBlank(objectApiName)) throw new ACA_Errors.ValidationException('objectApiName required.');

    String obj = objectApiName.trim();
    if (!Schema.getGlobalDescribe().containsKey(obj)) throw new ACA_Errors.ValidationException('Unknown object: ' + obj);

    ACA_EffectModel.Result out = new ACA_EffectModel.Result();
    out.objectApiName = obj;
    out.units = new List<ACA_EffectModel.Unit>();
    out.edges = new List<ACA_EffectModel.Edge>();
    out.cycles = new List<ACA_EffectModel.Cycle>();

    try {
      List<ACA_EffectModel.Unit> units = new List<ACA_EffectModel.Unit>();
      units.addAll(fetchFlowUnits(obj));
      units.addAll(fetchTriggerUnits(obj));

      Map<String, ACA_EffectModel.Unit> unitById = new Map<String, ACA_EffectModel.Unit>();
      List<ACA_Graph.Node> nodes = new List<ACA_Graph.Node>();
      for (ACA_EffectModel.Unit u : units) {
        unitById.put(u.id, u);
        ACA_Graph.Node n = new ACA_Graph.Node();
        n.id = u.id;
        if (u.reads != null) n.reads.addAll(u.reads);
        if (u.writes != null) n.writes.addAll(u.writes);
        nodes.add(n);
      }

      List<ACA_Graph.Edge> edges = ACA_Graph.buildEdges(nodes);
      out.unitCount = units.size();
      out.edgeCount = edges.size();

      for (ACA_Graph.Edge e : edges) {
        ACA_EffectModel.Edge ee = new ACA_EffectModel.Edge();
        ee.fromId = e.fromId;
        ee.toId = e.toId;
        ee.fields = new List<String>(); ee.fields.addAll(e.fields); ee.fields.sort();
        out.edges.add(ee);
      }

      Set<String> nodeIds = new Set<String>();
      for (ACA_Graph.Node n : nodes) nodeIds.add(n.id);

      List<ACA_CycleFinder.CyclePath> cps = ACA_CycleFinder.findCycles(edges, nodeIds);
      Integer idx = 1;
      for (ACA_CycleFinder.CyclePath cp : cps) {
        ACA_EffectModel.Cycle c = new ACA_EffectModel.Cycle();
        c.cycleId = 'CYCLE-' + String.valueOf(idx++);
        c.pathUnitIds = cp.nodeIds;

        Set<String> fields = new Set<String>();
        List<String> unitNames = new List<String>();
        for (Integer i = 0; i < cp.nodeIds.size(); i++) {
          String a = cp.nodeIds[i];
          String b = cp.nodeIds[(i+1)%cp.nodeIds.size()];
          unitNames.add(unitById.get(a).name);

          for (ACA_EffectModel.Edge ee : out.edges) if (ee.fromId == a && ee.toId == b) fields.addAll(ee.fields);
        }

        c.fieldsInCycle = new List<String>(); c.fieldsInCycle.addAll(fields); c.fieldsInCycle.sort();
        c.risk = riskForCycle(unitById, cp.nodeIds, fields);
        c.suggestedReproducer = ACA_Reproducer.suggest(obj, unitNames, fields);
        out.cycles.add(c);
      }

      out.cycleCount = out.cycles.size();
      out.units = units;
      out.verdict = (out.cycleCount == 0) ? 'CONVERGENT' : 'POTENTIAL_OSCILLATION';
      out.notes = (out.cycleCount == 0) ? 'No feedback cycles detected in the effect graph.' :
        'Feedback cycle(s) detected. Review cycle paths and test in a sandbox.';

      String summary = out.verdict + ' • units=' + out.unitCount + ' • cycles=' + out.cycleCount;
      ACA_RunService.recordRun(obj, true, summary, ACA_Json.stringify(out), started);
      return out;

    } catch (Exception e) {
      ACA_RunService.recordRun(obj, false, 'FAILED • ' + e.getMessage(), '{"error":' + JSON.serialize(e.getMessage()) + '}', started);
      throw e;
    }
  }

  private static String riskForCycle(Map<String, ACA_EffectModel.Unit> unitById, List<String> path, Set<String> fields) {
    Map<String,Integer> wc = new Map<String,Integer>();
    for (String id : path) {
      ACA_EffectModel.Unit u = unitById.get(id);
      if (u == null || u.writes == null) continue;
      for (String f : u.writes) {
        if (!fields.contains(f)) continue;
        wc.put(f, (wc.containsKey(f) ? wc.get(f) : 0) + 1);
      }
    }
    for (String f : wc.keySet()) if (wc.get(f) >= 2) return 'HIGH';
    if (path.size() >= 4) return 'MEDIUM';
    return 'LOW';
  }

  private List<ACA_EffectModel.Unit> fetchTriggerUnits(String objectApiName) {
    String soql = 'SELECT Id, Name, Status, TableEnumOrId, Body FROM ApexTrigger WHERE Status = \'Active\' AND TableEnumOrId = \''
      + objectApiName.replace('\\','\\\\').replace('\'','\\\'') + '\' ORDER BY Name';

    ACA_ToolingClient.ToolingQueryResult qr = tooling.query(soql);
    List<ACA_EffectModel.Unit> out = new List<ACA_EffectModel.Unit>();

    for (Map<String,Object> r : qr.records) {
      String name = (String) r.get('Name');
      String status = (String) r.get('Status');
      String body = (String) r.get('Body');

      ACA_EffectExtractor.Effect eff = ACA_EffectExtractor.fromTriggerBody(objectApiName, body);

      ACA_EffectModel.Unit u = new ACA_EffectModel.Unit();
      u.id = 'TRIG:' + name;
      u.name = name;
      u.unitType = 'TRIGGER';
      u.status = status;
      u.reads = new List<String>(); u.reads.addAll(eff.reads); u.reads.sort();
      u.writes = new List<String>(); u.writes.addAll(eff.writes); u.writes.sort();
      u.detail = 'ApexTrigger on ' + objectApiName;
      out.add(u);
    }
    return out;
  }

  private List<ACA_EffectModel.Unit> fetchFlowUnits(String objectApiName) {
    String soql = 'SELECT Id, ApiName, Label, ProcessType, TriggerType, ObjectType, ActiveVersionId FROM FlowDefinitionView WHERE ActiveVersionId != null';
    ACA_ToolingClient.ToolingQueryResult qr = tooling.query(soql);

    List<ACA_EffectModel.Unit> out = new List<ACA_EffectModel.Unit>();
    for (Map<String,Object> r : qr.records) {
      String objectType = (String) r.get('ObjectType');
      if (objectType == null || objectType != objectApiName) continue;

      String apiName = (String) r.get('ApiName');
      String label = (String) r.get('Label');
      String triggerType = (String) r.get('TriggerType');
      String processType = (String) r.get('ProcessType');
      String activeVersionId = (String) r.get('ActiveVersionId');

      Map<String,Object> flow = tooling.getSObject('Flow', (Id) activeVersionId);
      String metadataJson = (flow != null && flow.containsKey('Metadata')) ? JSON.serialize(flow.get('Metadata')) : JSON.serialize(flow);

      ACA_EffectExtractor.Effect eff = ACA_EffectExtractor.fromFlowMetadataJson(metadataJson);

      ACA_EffectModel.Unit u = new ACA_EffectModel.Unit();
      u.id = 'FLOW:' + apiName;
      u.name = apiName;
      u.unitType = 'FLOW';
      u.status = 'ACTIVE';
      u.reads = new List<String>(); u.reads.addAll(eff.reads); u.reads.sort();
      u.writes = new List<String>(); u.writes.addAll(eff.writes); u.writes.sort();
      u.detail = 'Label=' + label + ' • TriggerType=' + triggerType + ' • ProcessType=' + processType;
      out.add(u);
    }
    return out;
  }
}
