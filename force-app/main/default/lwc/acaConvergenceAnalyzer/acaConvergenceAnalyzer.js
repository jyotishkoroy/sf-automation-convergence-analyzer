import { LightningElement, track } from 'lwc';
import listSObjects from '@salesforce/apex/ACA_AnalyzerController.listSObjects';
import analyze from '@salesforce/apex/ACA_AnalyzerController.analyze';
import recentRuns from '@salesforce/apex/ACA_AnalyzerController.recentRuns';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class AcaConvergenceAnalyzer extends LightningElement {
  @track objectApiName = 'Account';
  @track objectOptions = [];
  @track result;
  @track error;
  @track hint;
  @track recentRuns;
  @track running = false;

  connectedCallback() {
    this.hint = 'Tip: start with Account/Opportunity/Case and review any cycles.';
    this.loadObjects();
    this.loadRecentRuns();
  }

  get runDisabled() {
    return this.running || !this.objectApiName;
  }

  get hasCycles() {
    return this.result && this.result.cycleCount && this.result.cycleCount > 0;
  }

  async loadObjects() {
    this.error = undefined;
    try {
      const objs = await listSObjects();
      this.objectOptions = (objs || []).slice(0, 500).map(o => ({ label: o, value: o }));
    } catch (e) {
      this.error = this.normalizeError(e);
    }
  }

  async loadRecentRuns() {
    try {
      this.recentRuns = await recentRuns({ limitSize: 8 });
    } catch (e) {
      // ignore
    }
  }

  handleObjectChange(evt) {
    this.objectApiName = evt.detail.value;
  }

  async runAnalysis() {
    this.running = true;
    this.error = undefined;
    this.result = undefined;

    try {
      const r = await analyze({ objectApiName: this.objectApiName });
      this.result = r;

      const variant = r.verdict === 'CONVERGENT' ? 'success' : 'warning';
      this.dispatchEvent(new ShowToastEvent({
        title: 'Analysis completed',
        message: `${r.verdict} — units=${r.unitCount}, cycles=${r.cycleCount}`,
        variant
      }));

      await this.loadRecentRuns();
    } catch (e) {
      this.error = this.normalizeError(e);
      this.dispatchEvent(new ShowToastEvent({ title: 'Analysis failed', message: this.error, variant: 'error' }));
    } finally {
      this.running = false;
    }
  }

  normalizeError(e) {
    if (!e) return 'Unknown error';
    if (typeof e === 'string') return e;
    const body = e.body;
    if (body) {
      if (Array.isArray(body)) return body.map(x => x.message).join('; ');
      if (typeof body.message === 'string') return body.message;
    }
    if (typeof e.message === 'string') return e.message;
    try { return JSON.stringify(e); } catch (_e) { return 'Unknown error'; }
  }
}
