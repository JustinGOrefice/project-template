# Template App

One or two sentences on what Template App does and who it's for.

<!-- template:start -->
## Using this template

This repository is a GitHub template. It sets up a Python 3.15 project managed with uv,
plus the tooling NoNews and Hearth share: ruff, strict mypy, pytest with an 80% coverage
floor, pre-commit with gitleaks, CI, Dependabot with auto-merge, CodeQL and a ruleset
that protects `main`.

1. On GitHub, choose **Use this template → Create a new repository**, or run
   `gh repo create <name> --template JustinGOrefice/project-template --private --clone`.
2. In the new clone, run `scripts/init.sh <project-name> "One-line description"`.
   It renames `template_app` / `template-app` / `Template App` everywhere, sets the
   license year and the commit email to your GitHub noreply address, locks and installs
   the dependencies, installs the git hooks, runs every check and deletes itself and
   this section.
3. Commit the result, push, and run `scripts/github-setup.sh` once. It applies the repository
   settings (squash and rebase merges only, auto-merge, delete merged branches, Dependabot
   security updates, secret scanning) and the "Protect main" ruleset in
   [.github/rulesets/protect-main.json](.github/rulesets/protect-main.json).

Not using Python? Delete `src/`, `tests/`, `pyproject.toml`, `uv.lock`, `uv.toml` and
`.python-version`, and replace the Python jobs in `ci.yml`, the local hooks in
`.pre-commit-config.yaml` and the `uv` entry in `dependabot.yml`. The rest is
language-neutral.

**Private repositories on a free plan:** GitHub doesn't enforce rulesets, auto-merge,
CodeQL or dependency review there. The CodeQL and dependency-review jobs skip themselves
on private repositories, and `github-setup.sh` warns about the settings GitHub refuses.
Everything works fully once the repository is public.
<!-- template:end -->

## Quick start

```bash
uv sync                       # create .venv with the project and its dev tools
uv run template-app --help
```

## Development

```bash
uv run pre-commit install     # once per clone: hooks run on commit and push
uv run pre-commit run --all-files

uv run ruff check --fix && uv run ruff format
uv run mypy
uv run pytest                 # fails below 80% coverage
```

Every check runs again in CI. `main` is protected: changes go through a pull request, the
checks must pass, and pull requests are squash-merged. Dependabot opens weekly pull
requests. Minor and patch updates merge themselves once CI passes; majors wait for review.

## Layout

```
src/template_app/   the package
tests/              pytest tests
scripts/            maintenance scripts
.github/            CI workflows, Dependabot, issue and PR templates, ruleset
```

## License

[MIT](LICENSE)
