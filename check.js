/**
 * Offline triage for no-spend opportunities.
 * Input is five answers (true, false, or null), never wallet details.
 * "review" means only that no listed blockers were reported.
 * This does not verify a website, authorize a signature or predict a reward.
 */
(function () {
  'use strict';

  const fields = ['secret', 'deposit', 'fee', 'signature', 'verified'];

  globalThis.checkTask = function checkTask(answers) {
    const input = answers && typeof answers === 'object' && !Array.isArray(answers)
      ? answers : {};
    const reasons = [];
    let unknown = false;
    for (const key of fields) {
      const value = Object.prototype.hasOwnProperty.call(input, key) ? input[key] : null;
      if (typeof value !== 'boolean') {
        unknown = true;
      } else if (key === 'verified' ? !value : value) {
        reasons.push(key);
      }
    }
    if (unknown) reasons.push('unknown');

    // Keep all findings even if a higher-priority rule already decided the status.
    let status = 'review';
    if (reasons.includes('secret')) status = 'stop';
    else if (reasons.includes('deposit') || reasons.includes('fee')) status = 'skip';
    else if (reasons.length) status = 'hold';
    return {status, reasons};
  };
})();
