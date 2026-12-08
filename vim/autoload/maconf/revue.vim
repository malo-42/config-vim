" ==============================================================
"  autoload/maconf/revue.vim : revue de code avec git (ouvrir les
"  fichiers modifiés, diff contre une référence), copier un chemin.
"  Commandes et raccourcis : conf/revue.vim
" ==============================================================

function! s:GitLines(args) abort
  if !executable('git')
    return []
  endif
  let out = systemlist('git -c core.quotepath=off ' . a:args)
  return v:shell_error ? [] : out
endfunction

function! maconf#revue#refs(A, L, P) abort
  return join(s:GitLines("for-each-ref --format='%(refname:short)' refs/heads refs/remotes refs/tags"), "\n")
endfunction

function! s:IsTextFile(f) abort
  return filereadable(a:f) && getfsize(a:f) < 1000000
        \ && a:f !~? '\.\(png\|jpe\?g\|gif\|ico\|webp\|pdf\|zip\|tar\|gz\|bz2\|xz\|7z\|o\|a\|so\|bin\|exe\|pyc\|woff2\?\|ttf\|otf\|mp[34]\|mov\|class\|jar\)$'
endfunction

function! s:OpenFiles(files) abort
  let files = filter(copy(a:files), {_, f -> s:IsTextFile(f)})
  if empty(files)
    echohl WarningMsg | echo 'Aucun fichier à ouvrir' | echohl None
    return
  endif
  if len(files) > 50
        \ && confirm(len(files) . ' fichiers, tous les ouvrir ?', "&Oui\n&Non", 2) != 1
    return
  endif
  for f in files[1:]
    execute 'badd ' . fnameescape(f)
  endfor
  execute 'edit ' . fnameescape(files[0])
  echo len(files) . ' fichiers ouverts : H / L pour naviguer, Espace+1..9 pour sauter'
endfunction

function! maconf#revue#ouvrir_tout(...) abort
  let files = []
  if a:0 == 0
    let files = s:GitLines('ls-files')
    if empty(files)
      let files = filter(glob('**/*', 0, 1), '!isdirectory(v:val)')
    endif
  else
    for pat in a:000
      call extend(files, glob(pat, 0, 1))
    endfor
  endif
  call s:OpenFiles(files)
endfunction

function! maconf#revue#ouvrir_modifies(...) abort
  let base = a:0 && !empty(a:1) ? a:1 : 'HEAD'
  let root = get(s:GitLines('rev-parse --show-toplevel'), 0, '')
  if empty(root)
    echohl ErrorMsg | echo 'Pas un dépôt git' | echohl None
    return
  endif
  let range = base ==# 'HEAD' ? 'HEAD' : base . '...HEAD'
  let files = []
  let items = []
  for line in s:GitLines('diff --name-status --diff-filter=d ' . shellescape(range))
    let f = split(line, "\t")
    let path = fnamemodify(root . '/' . f[-1], ':.')
    call add(files, path)
    call add(items, {'filename': path, 'lnum': 1, 'text': f[0]})
  endfor
  if base ==# 'HEAD'
    for u in s:GitLines('ls-files --others --exclude-standard')
      call add(files, u)
      call add(items, {'filename': u, 'lnum': 1, 'text': '?'})
    endfor
  endif
  call setqflist([], ' ', {'title': 'Modifié vs ' . base, 'items': items})
  call s:OpenFiles(files)
endfunction

function! maconf#revue#diff_fin() abort
  for w in reverse(range(1, winnr('$')))
    if getbufvar(winbufnr(w), 'diff_base', 0)
      execute w . 'wincmd c'
    endif
  endfor
  diffoff!
endfunction

function! maconf#revue#diff_base(...) abort
  let ref = a:0 && !empty(a:1) ? a:1 : 'HEAD'
  if expand('%') ==# ''
    echo 'Buffer sans nom'
    return
  endif
  call maconf#revue#diff_fin()
  let rel = fnamemodify(expand('%:p'), ':.')
  let lines = systemlist('git show ' . shellescape(ref . ':./' . rel))
  if v:shell_error
    echohl ErrorMsg
    echo 'git show a échoué : fichier non suivi dans ' . ref . ' ?'
    echohl None
    return
  endif
  let ft = &filetype
  diffthis
  leftabove vnew
  setlocal buftype=nofile bufhidden=wipe noswapfile nobuflisted
  call setline(1, lines)
  let &l:filetype = ft
  let b:diff_base = 1
  execute 'file ' . fnameescape('[' . ref . '] ' . rel)
  setlocal nomodifiable
  diffthis
  wincmd p
endfunction

function! maconf#revue#copier_chemin(with_line) abort
  let p = expand('%:.') . (a:with_line ? ':' . line('.') : '')
  call setreg(has('clipboard') ? '+' : '"', p)
  echo 'Copié : ' . p
endfunction
