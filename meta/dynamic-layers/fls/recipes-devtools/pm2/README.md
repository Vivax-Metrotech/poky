# FLS PM2 Runtime Packaging

This public recipe packages unmodified PM2 and its complete locked dependency
graph. `npmsw` fetches each source archive using the integrity recorded in
`files/npm-shrinkwrap.json`. It does not copy a host-global installation or run
dependency lifecycle scripts. All runtime license files remain installed.

The only native optional dependency in this reviewed graph is `fsevents`, which
is Darwin-only and is excluded from the Linux runtime. Other packages remain
intact. A relative module symlink preserves `/usr/lib/node_modules/pm2` and the
four existing CLI entry points while sharing the flat dependency tree once.

`do_pm2_security_audit` uses the native Node tool to audit the exact fetched
graph, checks its PM2 version against the manifest and emits
`tmp/deploy/security/pm2-npm.json`. It is unstamped and fails on any advisory or
incomplete/inconsistent response. FLS production image assessment depends on
this task explicitly, including cached-image and RAUC-bundle builds.

The separately maintained product service belongs in `meta-fls`. Host smoke
tests do not replace on-device validation of the selected ARM Node runtime and
the production service.
