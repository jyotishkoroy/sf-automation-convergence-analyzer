/**
 * Quick CLI run:
 *   sfdx force:apex:execute -f scripts/apex/run_analysis.apex -u <alias>
 */
ACA_EffectModel.Result r = new ACA_Analyzer().analyze('Account');
System.debug(ACA_Json.pretty(r));
