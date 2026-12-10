Can you help me plan a new project for note taking?

It is mostly a convention, but I want different utility programs that solidifies and enforces this convention. The convention is explained in [[plan#note taking system]].

How project is split up is explained in [[plan#separation]].

## note taking system

This is a way of organizing notes that maximizes for many things, but here are the primary **non-functional goals**:
- low effort writing
- low effort maintaining
- navigating

Secondary goals:
- easy reading
- expressive formatting

Below are some **functional goals**:
- compatibility
  - text editor
    - should be possible to utilize most features with common functions in most text editors like: filename search, content search and Markdown LSP
  - phone
    - should be at least readable from a phone, if not writable as well. See Obsidian.
- references: take snapshots of extarnal references, so they are saved and claims are reproducible

The way this will be handled are with these different concepts:
- [[plan#tree-tags]]
- [[plan#web of links]]
- [[plan#semantic similarity]]

## enforcement

Since this project puts concept first, enforcement is not strict.

Below are soft rules:
- [[plan#rules, direction]]

## tree-tags

One powerful way of organizing data is hierarchical tags. This allows you to add multiple different tags to one note, as opposed to folders, where each note can only be in one folder at the time. In addition, the hierarchy tree allows you to group tags based on specificity, and also navigate tags with exatly the limitations of folder like structures. This means one tag can only be in one place at the time. In this case, the limitation is good. 

Implementation explained in [[plan#tree-tags by folder]].

## tree-tags: inheritance

When a *tree-entry* links to a *log entry* A, tags are derived to it. But what about if another *log entry* B links to A again, does in get tags indirectly?

I think this could allow interesting relations. But to avoid tags cascading out of control, and everyone having all tags after a while, a *tag weigth* may be introduced?

This can be added in the future, but for now, just allow direct tags.

## tree-tags by folder

To implement [[#tree-tags]], while still respecting the **functional goal** of **compatibility**, the file system will be used to add tags to notes. 

Because log entries are put in [[plan#note store]], they can be universally linked to. This means you can link to the entries from multiple locations, and you get the *many to many* property of *tags*. 

To express the hierachy, documents are created with links inside them, and the *tags* are derived from the path in `./tree/`.
- prepend parent directories as parent tags
- if namen `dir.md`, this is the document of the parent folder. Links inside get this tag.

Example:
- `music.md`
- `food/`
  - `dir.md`
  - `fruit/`
    - `dir.md`
    - `apple.md`
  - `meat.md`

## notes structure

Notes will be located in a configurable folder on the users computer. Inside the root of this folder, the following files are expected:
- `./index.md`: notes entrypoint or start page.
- `./tree/`: place tag tree here. Contains roots for all entries in `./log/`
  - [[plan#tree-tags by folder]]
- `./log/`: timestamped log entries. Either rooter from `./tree/`, or linked to by other entries here
  - [[plan#note store]]

## note store

Notes are split into small units, called *log entries*. This is for two reasons:
- linkable: addressable from everywhere, using a static filename
- dated: timestamp is contained in filename. This is to address maintenance, [[#honest notes]]

This store can grow indefinately. Probably not needed, but we will introduce sharding anyways.

**Name format**:
- shard: year, like `2026/`
- filename: timestamp on str format "%Y%m%d%H%M" + extension
  - if two are created the same minute, the most recent will be bumped a minute into the future
  - we want short file names, so time zone will be locked to `Norway/Oslo UTC+1`
  - extension will most likely be markdown, see [[plan#markup]]
  - encrypted: extension can change based on encrytion [[plan#lock]]
- example: `./log/2026/202612041601.md`

This can be linked to from everywhere, based on what linking solution is chosen: [[plan#linking mechanism]].
- wikilink example:
  - `[[202612041601]]`
  - `[[202612041601#my day]]`: with markdown heading

The enties are immutable by convention, but this is not enforced. This is because the user may still want to do insignificant edits from the future, like fixing typos.
  
## honest notes

Because thought are a product of time and experiences, they change, and this needs to be reflected in note taking.

At the knowledge base grows, it becomes untenable to keep all paragraphs and sentences up to date. My solution to this is to put notes into units, and timestamp them [[#note store]].

This way, it is clear when the note was written, and instead of editing it, the user will have to link back to it with an updated thought or opinion. This makes reading a bit more confusing, but keeps the notes honest.

## web of links

Connect notes together with links, creating a web. 

This can be done through some *markdown* flavours support for *wikilinks*. 

This will be implemented with [[plan#linking mechanism]].

## linking mechanism

Links are a big part of this project [[plan#web of links]]. How will they be created?

It would be preferred to decouple the Markup Language [[plan#markup]]. That beeing said, *wikilinks* are a feature of some markdown flavours that would fit this projet perfectly.

## semantic similarity

Use embedding search to connect notes and part of notes through semantic similarity.

These connections can be expressed in:
- search
- frontend ui elements

## separation

The different mechanisms working together in a project can exist on a physical level, as modules, or inside the code architecture, but sometimes only on a conceptual level. That is why I split project parts into two different categories:
- [[plan#separation: abstract]]: stays pretty constant throughout the project
- [[plan#separation: concrete]]: may change based on techical details

### separation: abstract

- engine
  - indexer
  - parser
  - embedder: [[plan#semantic similarity]]
  - lock: [[#lock]
  - link manager: [[#link manager]]
  - validator: enforce structure
  - search: [[#search engine]]
- frontend: [[#frontend]]
- backend
- cli

### separation: concrete

How we will organize [[plan#separation: abstract]] physically will have to be discussed.

This choice may be dependant on programming language choice. Possible limitations that I can think of:
- embedder: machine learning is often constrained to python, while the vector search itself is easy to implement in whatever you want.
- parser: for markdown as notes-language, you may need a language with a good markdown parser.

In the future, I want to create a plugin that helps this workflow, in my favorite text editor, Helix. Helix does not currently support plugins, but I will either use a fork, run custom commands from a binary, or switch to Kakoune.

## markup

I think it is desirable that the markup language should be decoupled from the other mechanisms of this project. This is because we way want to change this in the future, and it should have minimal impact on the other mechanisms, except for maybe [[plan#linking mechanism]].

## lock

Some notes contain sensitive information, and are therefore encrypted. This is decided by the extension in the store [[plan#note store]].

## frontend

This would be a later step in the project, and will visualize the features, but only as a readonly website. A text editor will still be needed to edit the notes locally.

## link manager

This concept is currently unclear, but it would be interesting to run both health checks, analysis and visualization on the [[plan#web of links]]. This could be to warn about orphans or near-orphans, to discovers patterns in link web and for cool insights beyond just text. 

## search engine

Because notes are stored in a semi-opaque way, [[plan#note store]], in addition to links and tags a search engine should be made available.

This should search by different concepts:
- tags
- headings
- text content
- semantic similarity [[plan#semantic similarity]]
- related notes by link frequency [[plan#link manager]]

This will help with linking related notes, and finding ideas quickly. It should put an emphasis on rarely used notes, so nothing is forgotten about.

## rules, direction

Immutable cannot link to mutable.

That means these are illegal:
- log to tree
- log to newer log

These are legal:
- tree to log
- new log to old log
