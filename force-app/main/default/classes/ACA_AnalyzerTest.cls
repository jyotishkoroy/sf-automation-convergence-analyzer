@IsTest
private class ACA_AnalyzerTest {
  @IsTest
  static void detects_cycle_in_mock_graph() {
    ACA_Analyzer a = new ACA_Analyzer(new ACA_ToolingClientMock());
    ACA_EffectModel.Result r = a.analyze('Account');

    System.assertEquals('POTENTIAL_OSCILLATION', r.verdict);
    System.assert(r.cycleCount > 0);
    System.assertEquals(2, r.units.size());
  }

  @IsTest
  static void rejects_unknown_object() {
    ACA_Analyzer a = new ACA_Analyzer(new ACA_ToolingClientMock());
    try {
      a.analyze('NotARealObject__c');
      System.assert(false);
    } catch (Exception e) {
      System.assert(e.getMessage().contains('Unknown object'));
    }
  }
}
