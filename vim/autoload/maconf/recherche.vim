" ==============================================================
"  autoload/maconf/recherche.vim : fichiers récents, :find en fuzzy,
"  grep vers la quickfix, ctags. Réglages : conf/recherche.vim
" ==============================================================

" Fichiers récents (v:oldfiles) : choisir un numéro
function! maconf#recherche#recents() abort
  let fichiers = filter(copy(v:oldfiles),
        \ 'filereadable(expand(v:val)) && v:val !~# "/\\.git/"')[:19]
  if empty(fichiers)
    call maconf#avertir('Aucun fichier récent')
    return
  endif
  let choix = inputlist(['Fichiers récents :']
        \ + map(copy(fichiers), '(v:key + 1) . ". " . fnamemodify(v:val, ":~:.")'))
  if choix >= 1 && choix <= len(fichiers)
    execute 'edit ' . fnameescape(expand(fichiers[choix - 1]))
  endif
endfunction

" --- :find en fuzzy (Vim 9.1+) ---
let s:project_files = []
let s:find_wildmode = exists('*wildtrigger') ? 'noselect:full' : 'full'

" Fichiers du projet, avec rg s'il est là, sinon avec glob()
function! s:ListProjectFiles() abort
  if executable('rg')
    let cmd = 'rg --files --hidden --max-depth ' . g:maconf_find_profondeur
    for pat in map(copy(g:maconf_find_ignorer), '"!" . v:val') + ['!*.o', '!*.pyc']
      let cmd .= ' --glob ' . shellescape(pat)
    endfor
    let found = systemlist(cmd)
    if v:shell_error == 0
      return found
    endif
  endif
  let files = []
  for depth in range(1, g:maconf_find_profondeur)
    call extend(files, glob(repeat('*/', depth - 1) . '*', 0, 1))
  endfor
  let motif = '\%(^\|/\)\%(' . join(map(copy(g:maconf_find_ignorer), 'escape(v:val, ".")'), '\|')
        \ . '\)/\|\.\%(o\|pyc\)$'
  return filter(files, '!isdirectory(v:val) && v:val !~# motif')
endfunction

function! maconf#recherche#fuzzy(cmdarg, cmdcomplete) abort
  if empty(s:project_files)
    let s:project_files = s:ListProjectFiles()
  endif
  if empty(a:cmdarg)
    return s:project_files
  endif
  return matchfuzzy(s:project_files, a:cmdarg)
endfunction

" Ligne de commande : la liste est refaite à chaque fois ; pendant un
" :find, les propositions s'affichent dès la frappe
function! maconf#recherche#ligne_entree() abort
  let s:project_files = []
  let s:saved_wildmode = &wildmode
endfunction

function! maconf#recherche#ligne_sortie() abort
  let &wildmode = s:saved_wildmode
endfunction

function! maconf#recherche#ligne_changee() abort
  if getcmdline() !~# '^\s*\%(vert\%[ical]\s\+\)\=\%(s\|tab\)\=fin\%[d]\s'
    return
  endif
  let &wildmode = s:find_wildmode
  if exists('*wildtrigger')
    call wildtrigger()
  endif
endfunction

" Recherche : mode 'mot' (mot entier), 'litteral' (texte exact) ou 'regex'
function! maconf#recherche#grep(texte, mode) abort
  if empty(a:texte)
    return
  endif
  let rg = executable('rg')
  let options = {'mot': '-w', 'litteral': '-F', 'regex': rg ? '' : '-E'}[a:mode]
  " shellescape(…, 1) protège % et #, escape() protège | pour :grep
  execute 'silent grep! ' . options . ' -- ' . escape(shellescape(a:texte, 1), '|')
  redraw!
  call maconf#quickfix('grep « ' . a:texte . ' »')
endfunction

function! maconf#recherche#ctags() abort
  if !executable('ctags')
    echohl ErrorMsg | echo 'ctags introuvable (installer universal-ctags)' | echohl None
    return
  endif
  call system('ctags -R .')
  echo 'tags régénéré'
endfunction
