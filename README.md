# winold

Old Windows and Resource Kit commands rebuilt in batch: DelProf, DELTREE, freedisk, kill, sleep, tlist, uptime and more.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.1 |
| category | compat |
| bin | `DelProf` `DELTREE` `freedisk` `ifmember` `kill` `now` `pulist` `sleep` `SUBINACL` `timethis` `tlist` `uptime` |
| shim | no |
| depends | [acct][] [argp][] [dt][] |
| license | MIT |

Commands that Windows and its Resource Kits once had and dropped, rebuilt in batch: `DELTREE`, `DelProf`, `SUBINACL`, `freedisk`, `ifmember`, `kill`, `now`, `pulist`, `sleep`, `timethis`, `tlist`, `uptime`. No shims: put `.babin\winold` on `PATH`, or call them by path.

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## Install

```bat
batget install winold
```

## Status

Works. The code follows the second banix calling convention; output and exit codes match the first version. Every command also comes as one `.bat` file in the release.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).

[acct]: https://github.com/slnknrr-dev/acct-lib-in-batchfile-for-pm_batget
[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[dt]: https://github.com/slnknrr-dev/dt-lib-in-batchfile-for-pm_batget
