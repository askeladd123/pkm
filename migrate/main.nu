const NOTES_OLD = '/home/ask/sync-small/notater'
const NOTES_NEW = '/home/ask/sync-small/notater-v2'
const TREE = $NOTES_NEW | path join 'tree'
const LOG = $NOTES_NEW | path join 'log'

# Matches a top-level "# log" heading line
const LOG_HEADING = '(?m)^# log *$'

# Loose entry pattern: anything starting with "## <digit>" is an entry; the title is optional.
# The date is validated separately, so malformed dates get reported instead of silently dropped.
const ENTRY = '(?ms)^## (?<time>\d[^:\n]*?) *(?:: *(?<title>[^\n]*))?(?:\n|\z)(?<content>.*?)(?=^## \d|^# |\z)'

def main [] {
  # Check both targets before writing anything, so a failed run leaves nothing half-done
  for dir in [$TREE $LOG] {
    if ($dir | path exists) and (ls --all $dir | is-not-empty) {
      error make {msg: $'($dir) is not empty, refusing to overwrite'}
    }
  }

  let parsed = parse-files | add-ids
  $parsed | create-log-entries
  $parsed | reject content | create-tree
  copy-rest ($parsed.src_path | uniq)
}

def note-files [] {
  glob $'($NOTES_OLD)/**/*.md' --exclude ['**/hemmelig/**']
}

# Copies notes that had no log entries into the tree unchanged
def copy-rest [migrated: list<string>] {
  for path in (note-files) {
    let rel = $path | path relative-to $NOTES_OLD
    if $rel in $migrated { continue }
    let dest = $TREE | path join $rel
    mkdir ($dest | path dirname)
    cp $path $dest
  }
}

def create-tree [] {
  for file in ($in | group-by --to-table src_path) {
    let links = $file.items | each {|e| $'- [[($e.store_id)#($e.title)]]' } | str join "\n"

    let parts = read-note ($NOTES_OLD | path join $file.src_path) | split row --regex $LOG_HEADING
    let before = $parts | first | str trim --right
    # Text between "# log" and the first entry is kept above the links
    let preamble = $parts | last | split row --regex '(?m)^## \d' | first | str trim

    let dest = $TREE | path join $file.src_path
    mkdir ($dest | path dirname)

    let body = [$before '# log' $preamble $links] | where $it != '' | str join "\n\n"
    $"($body)\n" | save --progress $dest
  }
}

def create-log-entries [] {
  let table = $in | insert store_dir { $in.store_id | str substring 0..3 }

  mkdir --verbose $LOG
  for dir in ($table.store_dir | uniq) {
    mkdir --verbose ($LOG | path join $dir)
  }

  for e in $table {
    $"# ($e.title)\n\n($e.content)\n" | save --progress ([$LOG $e.store_dir $'($e.store_id).md'] | path join)
  }
}

# Gives each entry an id from its date; entries on the same day get +1 minute each
def add-ids [] {
  group-by {|r| $r.time | format date '%Y%m%d' }
  | values
  | each {|day|
      $day | enumerate | each {|e|
        $e.item | insert store_id (($e.item.time + ($e.index * 1min)) | format date '%Y%m%d%H%M')
      }
    }
  | flatten
}

def parse-files [] {
  let results = note-files
    | each {|path|
        let rel = $path | path relative-to $NOTES_OLD
        parse-file $path
        | update entries { insert src_path $rel }
        | update errors { each {|e| $"($rel): ($e)" } }
      }

  # Report every problem in every file, then stop before anything is written
  let errors = $results.errors | flatten
  if ($errors | is-not-empty) {
    print --stderr ($errors | str join "\n")
    error make {msg: $"($errors | length) problem\(s\) in log sections, nothing written"}
  }

  # Sorting by file as well keeps the ids the same between runs
  $results.entries | flatten | sort-by time src_path
}

def parse-file [file: path]: nothing -> record {
  let text = read-note $file
  if $text !~ $LOG_HEADING { return {entries: [], errors: []} }

  let log = $text | split row --regex $LOG_HEADING | last

  let entries = $log
    | parse --regex $ENTRY
    | each {|r| {
        time: (try { $r.time | into datetime --format '%Y-%m-%d' } catch { null })
        raw_time: $r.time
        title: ($r.title | default '' | str trim)
        content: ($r.content | str trim)
      } }

  let bad_dates = $entries
    | where time == null
    | each {|r| $"invalid date: '## ($r.raw_time)'" }

  let bad_levels = $log | lines
    | where $it =~ '^#+ *\d' and $it !~ '^## \d'
    | each { $"wrong heading level: '($in)'" }

  # A "# " line ends the current entry, so the text after it would be lost.
  # This also catches comments inside code blocks; indent them or move the section above "# log".
  let top_level = $log | lines
    | where $it starts-with '# '
    | each { $"top-level heading inside log would cut an entry short: '($in)'" }

  {
    entries: ($entries
      | where time != null
      | reject raw_time
      | update title {|r| if ($r.title | is-empty) { 'Untitled' } else { $r.title } })
    errors: ($bad_dates | append $bad_levels | append $top_level)
  }
}

# Reads a note as text with Windows line endings normalized
def read-note [file: path]: nothing -> string {
  open --raw $file | str replace --all "\r\n" "\n"
}
