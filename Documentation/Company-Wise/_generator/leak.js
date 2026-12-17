// Unzip docx/xlsx text and search for other companies' names.
const JSZip = require('jszip'); const fs = require('fs');
const O = 'd:/CW Project/CW-HRMS-24/Documentation/Company-Wise/';
const set = {
  PKG: { dir: '01_PKG_Paikarighor/CW-HRMS_PKG_Documentation', bad: /SBR|Sayeman|SAYEMAN|simon|Mollah|Mollha|\bMF\b|mollahfasion|marico|tmc_|heritage|\brnd\b|Company [0-9]/gi },
  SBR: { dir: '02_SBR_SayemanBeachResort/CW-HRMS_SBR_Documentation', bad: /PKG|PAIKARI|paikari|Mollah|Mollha|\bMF\b|mollahfasion|marico|tmc_|heritage|\brnd\b|Company [0-9]/gi },
  MF:  { dir: '03_MF_MollahFashion/CW-HRMS_MF_Documentation', bad: /PKG|PAIKARI|paikari|SBR|Sayeman|SAYEMAN|simon|marico|tmc_|heritage|\brnd\b|Company [0-9]/gi },
};
(async () => {
  for (const [c, { dir, bad }] of Object.entries(set)) for (const ext of ['docx', 'xlsx']) {
    const z = await JSZip.loadAsync(fs.readFileSync(O + dir + '.' + ext));
    let txt = '';
    for (const n of Object.keys(z.files)) if (/\.xml$/.test(n)) txt += (await z.files[n].async('string')).replace(/<[^>]+>/g, ' ');
    const hits = [...txt.matchAll(bad)].map(m => txt.slice(Math.max(0, m.index - 40), m.index + 40).replace(/\s+/g, ' '));
    console.log(`${c}.${ext}: ${hits.length} hits`); hits.slice(0, 15).forEach(h => console.log('   …' + h));
  }
})();
