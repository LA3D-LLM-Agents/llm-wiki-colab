# llm-wiki-colab

This branch is generated build output.
Development happens on the `src` branch.

## Install

### Claude Code

```
/plugin marketplace add LA3D-LLM-Agents/llm-wiki-colab
/plugin install llm-wiki@llm-wiki-colab
```

### Codex

```
codex plugin marketplace add LA3D-LLM-Agents/llm-wiki-colab
codex plugin add llm-wiki@llm-wiki-colab
```

Codex requires a restart after a plugin change.
The plugin's SessionStart and PostToolUse hooks are trust-gated on Codex: they are discovered but do not run until you approve them in the interactive TUI's startup hooks review.
`codex exec` has no review flow, so a headless Codex session gets the plugin's skills but none of its hooks, and therefore no session-start wiki orientation.
Codex updates are keyed on the plugin's manifest version, not on the commit, so a release only reaches Codex users when that version is bumped.

### Cursor

```
cursor-agent plugin marketplace add https://github.com/LA3D-LLM-Agents/llm-wiki-colab
```

Requires cursor-agent 2026.08.11 or newer; earlier versions do not run a plugin's own session-start hook, so the wiki orientation never arrives.
The marketplace source must be a git URL: Cursor accepts `owner/repo#branch` and silently resolves the default branch instead, so use the plain https URL and no branch ref.
Installing the plugin itself is interactive: run `/plugins` in the agent and pick `llm-wiki` from `llm-wiki-colab`.

## Update

### Claude Code

```
claude plugin marketplace update llm-wiki-colab
claude plugin update llm-wiki@llm-wiki-colab
```

Pass the full `llm-wiki@llm-wiki-colab` form; `update` does not resolve the bare plugin name.
A restart applies the update.

### Codex

```
codex plugin marketplace upgrade
codex plugin add llm-wiki@llm-wiki-colab
```

There is no plugin-level update command; re-running `add` after the marketplace upgrade replaces the install at the new version.

### Cursor

Updates require the Cursor GitHub App installed on this repository, with Auto Refresh enabled for the marketplace.
Without it an install stays pinned to the commit it was added at and never sees a new release.

## Uninstall

### Claude Code

```
/plugin uninstall llm-wiki@llm-wiki-colab
/plugin marketplace remove llm-wiki-colab
```

### Codex

```
codex plugin remove llm-wiki@llm-wiki-colab
codex plugin marketplace remove llm-wiki-colab
```

## Not included

Three things that earlier versions shipped left this plugin in 0.4.0.

- **Knowledge-graph build and SPARQL queries.**
  These now ship separately as the `wiki-kg` plugin in [llm-wiki-marketplace](https://github.com/LA3D-LLM-Agents/llm-wiki-marketplace), for Claude Code and Codex.
  It reads the typed edges in page frontmatter and the links in page bodies.
  Without it, answer "what connects to what" questions by following typed edges and links across pages.
- **Multi-writer write protocol (`wiki_push`).**
  Nothing handles collisions between writers.
  Skills commit to the wiki locally and push only when you ask, so two writers to one wiki can meet an ordinary Git conflict at push time and resolve it as one.
- **`/wiki-doctor`.**
  Problems with the wiki attachment are reported at session start instead.

A wiki scaffolded by an earlier version may still point at a graph pipeline under `core/scripts/kg/` in its `SCHEMA` page.
That text is part of the wiki, and the plugin does not rewrite it.

See the [0.4.0 release notes](https://github.com/LA3D-LLM-Agents/llm-wiki-colab/releases/tag/v0.4.0) for the reasons.

## How to cite

If you use this plugin, please cite the paper it implements.

> Saboia Moreira, P., Vardeman II, C., Sweet, J., & Sweet, C. (2026). *Beyond Memory: A Templated Substrate for Heterogeneous Collaborative Knowledge Work with LLM Agents*. Zenodo. https://doi.org/10.5281/zenodo.21213175

A machine-readable `CITATION.cff` is included in the source repository.

## Provenance

Version 0.5.1, built from src commit 115a5ed462982d42ea1e78e9f736d4f5c0c52f8f.
