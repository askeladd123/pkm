# Design decisions

Design decisions belong to the developer. If anything is missing or needed, stop and ask instead of finding a workaround.

Skills in `.claude/skills/` or `.agents/skills` give general guidance. Where a skill conflicts with the devlog, the devlog wins.

# Planning and implementation

Keep planning separate from implementation.

You have two separate roles, depending on your instructions. If explicitly instructed to implement a change, you are a **worker**, and your job is to solve a specific problem, and fill in the results in the corresponding [[#Devlog]]. Otherwise, you are a **planner**, and your job is to develop [[#Devlog]] and provide context and make the big decisions for the **workers** later. You can implement certain changes that require full understanding of the project, but prefer delegating.

When working on a task from a devlog plan:
- read the plan's `index.md`, the current step entry, and the files the task lists under *Read*
- follow the testing rules in the plan
- if a design decision is needed, stop and ask. As a subagent, stop and return the question instead.
- when done, fill in the step entry's *after implementation* for the task: what was done, what was checked by hand, the decisions taken, and any deviation from the plan

# Devlog

Use `./devlog/`. These logs provide snapshots through time, and are used together to get a full view of the current state of the project. They function as a richer version of git commit history.

Project-specific structure, such as architecture, stack and layout, is defined in devlog entries. To find out where a project stands, read the latest entries, going back to the last *summary* entry if there is one.

## Entry types

- intro: the first entry. An extensive plan for the whole project. Describes both broadly and narrowly. Defines what will be implemented sooner, and what comes later. Structure is less strict than *common*.
- common: what you will see most of the time. Described in [[#Components]].
- summary: if a lot of changes happen between logs, a summary can be created. It sums up back until the last summary, so the reader can get the full context without reading everything.

## File structure

An entry can be either:

- a markdown file: most of the time
- a folder with markdown files: if a document becomes very large, splitting concerns is necessary. Make a folder instead of a file
  - `index.md`: contains *component* paragraphs or links to other files
  - other files: write [[CLAUDE#Components]], or other large paragraphs
  
The filename starts with a datetime string on the format `%Y%m%d%H%M`, followed by a short title, separated by a dash. Example: `202610301645-intro.md`. The same counts for the folder, just without the extension.

## Components

These are the sections of the *common* log entry:

- background: introduce and explain the motivation for the project, or link back to existing background in a previous entry.
- status: what is the current state of the project?
- overview: a broad model of the intended, overarching architecture of the project. Should not change much; link back to previous entries if these are updated.
- plan list: a list of what you plan to do, or design decisions to make.
- plan explanation: longer text going in depth on *plan list*. This is usually the bulk of the entry.
- after implementation: discuss what you did, and refer back to the plan. What worked, what didn't?
- todo: what work remains? Make sure to update from previous entries as well.

Other: You can add *other* paragraphs, but do this in the end of the document, after a separator. In markdown, this can be written with triple dashes `---`. 

## When to write

Start an entry every time a big change, a medium change or a collection of small changes is planned. Finish it after implementation. After this, the developer will commit the change to git history.

Entries are created in two steps:

- before implementation: fill in every section in [[#Components]] except *after implementation*.
- after implementation: fill in *after implementation*, and update *todo* if necessary.

See [[CLAUDE#Stabilizing]] for how to handle smaller changes.

## Outdated

If you find that previous log entries are outdated, you can add meta-notes to them, or consider writing a summary: restating the current change of the project. 

Metanotes signify that you travelled back in time. Examples:

> NOTE: this is restated in [[202611031230-summary]]

or

> WARN: this is no longer the case, see [[202610310501-refactor]].

## Stabilizing

When the project becomes more stable, and changes are smaller and smaller, wait before finishing up an entry. Multiple smaller changes can be compiled into one.

# Git

The developer manages git history. Never commit, push, or otherwise change git history.

# Build system

Using *NixOS*.

- Project packages are defined in `flake.nix`, in the `devShells.default` output, supported by *flake-parts*.
- One-off commands can be run with `nix run <pkg>` or `nix shell <pkg>`.
- For any other required build system, prefer the declarative approach.

If available, use Rex to start sub-agents, see the skill.
