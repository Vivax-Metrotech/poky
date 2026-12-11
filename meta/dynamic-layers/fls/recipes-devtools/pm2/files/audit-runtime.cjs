const { spawnSync } = require('node:child_process');
const { readFileSync, writeFileSync, renameSync } = require('node:fs');
const { join } = require('node:path');
const { createHash } = require('node:crypto');

function assess(root, execute = spawnSync) {
  const metadata = JSON.parse(readFileSync(join(root, 'package.json')));
  const runtime = JSON.parse(readFileSync(join(root, 'node_modules/pm2/package.json')));
  if (runtime.version !== metadata.dependencies.pm2) throw new Error('PM2 source/lock version mismatch');
  const result = execute('npm', ['audit', '--package-lock-only', '--json', '--audit=true', '--audit-level=low'], {
    cwd: root, encoding: 'utf8', maxBuffer: 32 << 20, timeout: 180000
  });
  if (result.error || ![0, 1].includes(result.status)) throw new Error('PM2 audit did not complete');
  const report = JSON.parse(result.stdout);
  const counts = report.metadata?.vulnerabilities;
  const levels = ['info', 'low', 'moderate', 'high', 'critical'];
  if (report.error || !counts || !Number.isSafeInteger(counts.total) || counts.total < 0 ||
      levels.some(level => !Number.isSafeInteger(counts[level]) || counts[level] < 0) ||
      levels.reduce((total, level) => total + counts[level], 0) !== counts.total ||
      (result.status === 1 && counts.total === 0)) {
    throw new Error('Invalid PM2 vulnerability response');
  }
  const hash = name => createHash('sha256').update(readFileSync(join(root, name))).digest('hex');
  return { format: 1, component: 'pm2', version: runtime.version, node: process.version, generated_at: new Date().toISOString(),
    package_sha256: hash('package.json'), lock_sha256: hash('npm-shrinkwrap.json'),
    vulnerabilities: counts, passed: counts.total === 0 };
}

module.exports = { assess };
if (require.main === module) {
  try {
    if (process.argv.length !== 4) throw new Error('Usage: audit-runtime.cjs SOURCE REPORT');
    const report = assess(process.argv[2]);
    const output = process.argv[3];
    const temporary = output + '.tmp.' + process.pid;
    writeFileSync(temporary, JSON.stringify(report, null, 2) + '\n');
    renameSync(temporary, output);
    console.log(`PM2 ${report.version}: ${report.vulnerabilities.total} npm advisories`);
    process.exitCode = report.passed ? 0 : 1;
  } catch (error) {
    console.error(error.message);
    process.exitCode = 1;
  }
}
