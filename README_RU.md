# winold

Старые команды Windows и Resource Kit, пересобранные на batch: DelProf, DELTREE, freedisk, kill, sleep, tlist, uptime и другие.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.0 |
| category | compat |
| bin | `DelProf` `DELTREE` `freedisk` `ifmember` `kill` `now` `pulist` `sleep` `SUBINACL` `timethis` `tlist` `uptime` |
| shim | no |
| depends | [acct][] [argp][] [dt][] |
| license | MIT |

Команды, которые были в Windows и её Resource Kit и пропали, пересобранные на batch: `DELTREE`, `DelProf`, `SUBINACL`, `freedisk`, `ifmember`, `kill`, `now`, `pulist`, `sleep`, `timethis`, `tlist`, `uptime`. Без обёрток: поставьте `.babin\winold` в `PATH` или вызывайте по пути.

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

## Установка

```bat
batget install winold
```

## Состояние

Работает. Код следует второму соглашению о вызове banix; вывод и коды выхода совпадают с первой версией. Каждая команда есть и одним файлом `.bat` в релизе.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).

[acct]: https://github.com/slnknrr-dev/acct-lib-in-batchfile-for-pm_batget
[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[dt]: https://github.com/slnknrr-dev/dt-lib-in-batchfile-for-pm_batget
