# The Workbench

How to organize the code, suites and notes you produce while walking this roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/testing/workspace ~/src/test-hunter
```

```bash
cd ~/src/test-hunter && git init && just up
```

## Why one workbench

The quests build on each other. The kata kit from E-Rank is ported to every language, the notes API gets an API suite, the Ledger is test driven and then turned into a service, and the Market grows from one app into a platform that every later track tests from its own angle. Keeping it all in one repository means one place to start the lab services, one pipeline that runs every suite, and a history that shows how your tests grew.

## The one rule

Load tests, scans, fuzzers, chaos experiments and attacks run only against software you own or run locally. The lab services in `compose.yaml` publish their ports to localhost only. Open source projects you test are cloned and run on your machine. Security findings in other people's projects go through their security policy, never a public issue.

## Layout

```
test-hunter/
├── compose.yaml        lab services: Postgres, Redis, RabbitMQ, MinIO, Mailpit, WireMock, Toxiproxy
├── justfile            up, down, test, test-all, report and per target tasks
├── katas/              the kata kit, one folder per language (python, ts, java, csharp, cpp, go, rust, ...)
├── targets/            systems under test you build: notes-api, ledger, taskboard, market
├── adopted/            notes, scripts and patches for the open source projects you test
├── tools/              the tools you build: runner, mocks, coverage, mutation, property library, fuzzer
├── lab/                fault profiles, load scripts, chaos experiments, security tests
└── journal/
    ├── sessions/       exploratory session notes, one file per session
    └── bugs/           bug reports you wrote, with links to the fix and the test
```

## Conventions

- **Every target has one command per level**: `just test <target>` runs the fast suite, `just test-all <target>` runs everything including containers and browsers. On Windows `just` uses PowerShell 7 and prefers a folder's `test.ps1` over its `test.sh`.
- **Every bug gets a test first.** A bug report in `journal/bugs/` links to the failing test that reproduced it and the commit that fixed it.
- **Session notes use one template** (`journal/sessions/TEMPLATE.md`): charter, areas, notes, bugs, issues, time split.
- **Reports are artifacts.** Every suite writes JUnit XML into `reports/` (ignored by git) so one pipeline can merge them.
- **Adopted projects stay upstream shaped.** Work on a branch of your fork, follow the project's style, and keep your own notes in `adopted/<project>/NOTES.md`.
- **Tools are tested with themselves** wherever possible, and with an established tool where not.

## The pipeline

One CI workflow runs lint and fast suites on every push, the container backed suites on pull requests, and the slow ones (soak tests, long fuzzing, full mutation runs) on a schedule. As the roadmap goes on, add sharding, test selection and quality gates to it rather than starting a new one: the pipeline is a target too.
