// Resume en consola los reportes de reports/static-analysis/ (npm audit y ESLint).
// Uso: node tools/static-analysis/summary.js <carpeta-de-reportes>
const fs = require('fs');
const path = require('path');

const dir = process.argv[2] || 'reports/static-analysis';

function readJson(file) {
  try {
    return JSON.parse(fs.readFileSync(file, 'utf8'));
  } catch {
    return null;
  }
}

if (!fs.existsSync(dir)) {
  console.log(`No existe ${dir}. Ejecuta primero: make audit o make lint`);
  process.exit(0);
}

const audits = fs.readdirSync(dir).filter((f) => /^npm-audit-.+\.json$/.test(f)).sort();
if (audits.length > 0) {
  console.log('\nnpm audit (vulnerabilidades de dependencias)');
  console.log('proyecto   crítica  alta  moderada  baja  total  dependencias');
  for (const file of audits) {
    const name = file.replace(/^npm-audit-|\.json$/g, '');
    const report = readJson(path.join(dir, file));
    const meta = report && report.metadata;
    if (!meta) {
      console.log(`${name.padEnd(10)} sin datos (revisa ${file})`);
      continue;
    }
    const v = meta.vulnerabilities;
    const cols = [v.critical, v.high, v.moderate, v.low, v.total].map((n) => String(n).padStart(5));
    console.log(`${name.padEnd(10)}${cols.join('  ')}  ${String(meta.dependencies.total).padStart(8)}`);
  }
}

const eslint = readJson(path.join(dir, 'eslint.json'));
if (eslint) {
  let errors = 0;
  let warnings = 0;
  const byRule = {};
  console.log('\nESLint (calidad y complejidad del código)');
  for (const file of eslint) {
    errors += file.errorCount;
    warnings += file.warningCount;
    for (const msg of file.messages) {
      const rule = msg.ruleId || 'parse-error';
      byRule[rule] = (byRule[rule] || 0) + 1;
    }
    const rel = path.relative(process.cwd(), file.filePath);
    console.log(`  ${rel.padEnd(28)} errores: ${file.errorCount}  avisos: ${file.warningCount}`);
  }
  console.log(`  TOTAL errores: ${errors}  avisos: ${warnings}`);
  for (const [rule, count] of Object.entries(byRule).sort((a, b) => b[1] - a[1])) {
    console.log(`    ${rule.padEnd(24)} ${count}`);
  }
}

if (audits.length === 0 && !eslint) {
  console.log(`No hay reportes en ${dir}.`);
}
