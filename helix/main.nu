
const WORKDIR = path self | path dirname
const NOTES_TREE = [$WORKDIR notes tree] | path join
const NOTES_LOG = [$WORKDIR notes log] | path join

def main [] {
  error make 'use subcommands'  
}

def 'main check' [] {
  check_root 
}

def new []: any -> record<dir:int stem:int ext:string> {
  let date = date now

  let dir = $date | format date '%Y'
  mut stem = $date | format date '%Y%m%d%H%M' | into int
  let ext = 'md'
  def filename [dir stem ext] { [$NOTES_LOG $dir $'($stem | into string).($ext)'] | path join }

  mkdir ($NOTES_LOG | path join $dir)
  loop {
    let path = filename $dir $stem $ext
    if ($path | path exists) {
      $stem += 1
    } else {
      touch $path
      break
    }
  }
  { dir:($dir | into int) stem:$stem ext:$ext }
}

def 'main new' [] {
  error make 'use subcommands'
}

def 'main new wikilink' [
  --output-format
] {
  let out = new
  $'[[($out.stem)]]'
}

def 'main init' [--fresh(-f)] {
  if $fresh { error make 'not implemented' }
  mkdir --verbose $NOTES_TREE
  mkdir --verbose $NOTES_LOG
}

type ErrLines = record<err.short:string err.long:string>

def check_root []: any -> ErrLines {
  tree
  tags
}

def check_tree []: any -> ErrLines {
    
}

def check_tags []: any -> ErrLines {
  let f = ls
}
