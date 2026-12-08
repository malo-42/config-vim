" ==============================================================
"  after/ftplugin/python.vim : réglages et commandes pour le Python
"  Analyse : flake8 et mypy uniquement, puis suppression des caches.
"  Tout est local au buffer.
" ==============================================================
if exists('b:did_maconf_ftplugin')
  finish
endif
let b:did_maconf_ftplugin = 1

" --------------------------------------------------------------
" 1. Options
" --------------------------------------------------------------
setlocal expandtab tabstop=4 shiftwidth=4 softtabstop=4
setlocal colorcolumn=80 foldmethod=indent foldnestmax=3
setlocal commentstring=#\ %s

" --------------------------------------------------------------
" 2. Outils
" --------------------------------------------------------------
" Racine du projet : le dossier qui contient .git, sinon celui du fichier
function! s:Racine() abort
  return maconf#racine(['.git'])
endfunction

" Supprime .mypy_cache et les dossiers __pycache__ sous la racine du
" projet, et rien d'autre
function! s:Nettoyer() abort
  let racine = s:Racine()
  let caches = glob(racine . '/**/__pycache__', 1, 1)
        \ + glob(racine . '/**/.mypy_cache', 1, 1)
        \ + glob(racine . '/.mypy_cache', 1, 1)
  let n = 0
  for d in uniq(sort(caches))
    let d = fnamemodify(d, ':p:h')
    " jamais dans un environnement virtuel ni dans node_modules
    if isdirectory(d) && index(['__pycache__', '.mypy_cache'], fnamemodify(d, ':t')) >= 0
          \ && stridx(d, racine . '/') == 0
          \ && d[len(racine):] !~# '/\%(\.\=venv\|env\|node_modules\|site-packages\)/'
      call delete(d, 'rf')
      let n += 1
    endif
  endfor
  return n
endfunction

let s:efm = '%f:%l:%c: %m,%f:%l: %m,%-G%.%#'

" Erreur de compilation Python : « File "x.py", line 3 » … « SyntaxError: … »
function! s:AnalyseCompile(lignes, dir) abort
  let fichier = ''
  let ligne = 0
  for l in a:lignes
    let m = matchlist(l, 'File "\(.\{-}\)", line \(\d\+\)')
    if !empty(m)
      let [fichier, ligne] = [m[1], str2nr(m[2])]
    endif
  endfor
  let message = get(filter(copy(a:lignes), 'v:val =~# ''^\h\w*\(Error\|Warning\)'''), -1, '')
  if empty(fichier) || empty(message)
    return []
  endif
  return [{'filename': fichier, 'lnum': ligne, 'text': '[python] ' . message, 'valid': 1}]
endfunction

" Environnement virtuel du projet : le premier dossier .venv ou venv qui
" contient bin/python, en remontant depuis le fichier. Sinon : ''
function! s:Venv() abort
  for nom in ['.venv', 'venv']
    let d = finddir(nom, expand('%:p:h') . ';')
    if !empty(d) && executable(fnamemodify(d, ':p') . 'bin/python')
      return fnamemodify(d, ':p:h')
    endif
  endfor
  return ''
endfunction

" Interpréteur : celui du venv du projet, sinon python3
function! s:Python() abort
  let venv = s:Venv()
  return empty(venv) ? 'python3' : venv . '/bin/python'
endfunction

" Outil (flake8, mypy) : celui du venv s'il y est, sinon celui du système
function! s:Outil(nom) abort
  let venv = s:Venv()
  return !empty(venv) && executable(venv . '/bin/' . a:nom) ? venv . '/bin/' . a:nom : a:nom
endfunction

" pytest s'il est importable par l'interpréteur, sinon unittest
" (calculé une fois par interpréteur)
let s:pytest = get(s:, 'pytest', {})
function! s:Pytest() abort
  let py = s:Python()
  if !has_key(s:pytest, py)
    call system(shellescape(py) . ' -c "import pytest" 2>/dev/null')
    let s:pytest[py] = !v:shell_error
  endif
  return s:pytest[py]
endfunction

" --------------------------------------------------------------
" 3. Commandes uniformes
" --------------------------------------------------------------
" :Lint : flake8 puis mypy sur le fichier, puis nettoyage des caches.
" Avec un venv, mypy regarde ses paquets (--python-executable).
function! s:Lint() abort
  let f = shellescape(expand('%:p'))
  let dir = s:Racine()
  let [flake8, mypy] = [s:Outil('flake8'), s:Outil('mypy')]
  let paquets = empty(s:Venv()) || mypy !=# 'mypy' ? ''
        \ : '--python-executable ' . shellescape(s:Python()) . ' '
  call maconf#etapes('Lint Python', [
        \ {'outil': 'flake8', 'requis': flake8, 'cmd': shellescape(flake8) . ' ' . f,
        \  'dir': dir, 'efm': s:efm},
        \ {'outil': 'mypy', 'requis': mypy,
        \  'cmd': shellescape(mypy) . ' --show-column-numbers --no-error-summary '
        \       . '--no-color-output --hide-error-context ' . paquets . f,
        \  'dir': dir, 'efm': s:efm},
        \ ], function('s:NettoyerMessage'))
endfunction

function! s:NettoyerMessage() abort
  let n = s:Nettoyer()
  return n ? n . ' cache(s) supprimé(s)' : ''
endfunction

" :Build : vérifie que le fichier compile (sans écrire de .pyc)
function! s:Build() abort
  let script = 'import sys; compile(open(sys.argv[1], "rb").read(), sys.argv[1], "exec")'
  let py = s:Python()
  call maconf#etapes('Build Python', [{'outil': 'python', 'requis': py,
        \ 'cmd': shellescape(py) . ' -B -c ' . shellescape(script) . ' ' . shellescape(expand('%:p')),
        \ 'dir': s:Racine(), 'analyse': function('s:AnalyseCompile')}])
endfunction

function! s:Run(args) abort
  silent! update
  execute '!' . shellescape(s:Python(), 1) . ' ' . shellescape(expand('%:p'), 1) . (empty(a:args) ? '' : ' ' . a:args)
  call s:Nettoyer()
endfunction

" :Test : tous les tests du projet ; :TestPkg : seulement ce fichier.
" -B et -p no:cacheprovider : ni .pyc ni .pytest_cache
function! s:Test(portee) abort
  silent! update
  let cible = a:portee ==# 'fichier' ? ' ' . shellescape(expand('%:p')) : ''
  let py = shellescape(s:Python())
  if s:Pytest()
    let cmd = py . ' -B -m pytest -p no:cacheprovider' . cible
  else
    let cmd = a:portee ==# 'fichier'
          \ ? py . ' -B -m unittest' . cible
          \ : py . ' -B -m unittest discover'
  endif
  call maconf#terminal('bas', s:Racine(), cmd)
endfunction

" Espace+cs : le test qui contient le curseur, dans sa classe s'il y en a
" une (pytest : fichier::Classe::test ; unittest : module.Classe.test)
function! s:TestSousCurseur() abort
  let l = search('^\s*\%(async\s\+\)\=def\s\+test\w*\s*(', 'bcnW')
  " le curseur doit être dans le corps de ce test, pas plus bas
  let fin = l
  while l && fin < line('.') && (getline(fin + 1) =~# '^\s*$' || indent(fin + 1) > indent(l))
    let fin += 1
  endwhile
  if !l || fin < line('.')
    call maconf#avertir('Le curseur n''est pas dans une fonction test_…')
    return
  endif
  let nom = matchstr(getline(l), 'def\s\+\zstest\w*')
  let classe = ''
  let c = l
  while indent(l) > 0 && c > 1
    let c -= 1
    if getline(c) =~# '^\s*class\s\+\h' && indent(c) < indent(l)
      let classe = matchstr(getline(c), 'class\s\+\zs\h\w*')
      break
    endif
  endwhile
  silent! update
  let racine = s:Racine()
  let py = shellescape(s:Python())
  if s:Pytest()
    let cible = expand('%:p') . (empty(classe) ? '' : '::' . classe) . '::' . nom
    let cmd = py . ' -B -m pytest -p no:cacheprovider -v ' . shellescape(cible)
  elseif empty(classe)
    call maconf#avertir('unittest ne lance un test que dans sa classe (ou installe pytest)')
    return
  else
    let module = substitute(fnamemodify(expand('%:p'), ':r')[len(racine) + 1 :], '/', '.', 'g')
    let cmd = py . ' -B -m unittest -v ' . shellescape(module . '.' . classe . '.' . nom)
  endif
  call maconf#terminal('bas', racine, cmd)
endfunction

command! -buffer Lint    call s:Lint()
command! -buffer Format  call maconf#formater('', 'Pas de formateur Python : seulement flake8 et mypy (:Lint)')
command! -buffer -nargs=* Run call s:Run(<q-args>)
command! -buffer Build   call s:Build()
command! -buffer Test    call s:Test('projet')
command! -buffer TestPkg call s:Test('fichier')
command! -buffer TestFunc call s:TestSousCurseur()

" --------------------------------------------------------------
" 4. Documentation et raccourcis
" --------------------------------------------------------------
" K : pydoc du mot sous le curseur (point compris : os.path.join), avec
" l'interpréteur du projet pour trouver ses paquets
function! s:Doc() abort
  let isk = &l:iskeyword
  setlocal iskeyword+=.
  let mot = expand('<cword>')
  let &l:iskeyword = isk
  let mot = substitute(mot, '^\.\+\|\.\+$', '', 'g')
  if empty(mot)
    return
  endif
  let sortie = systemlist('cd ' . shellescape(s:Racine()) . ' && '
        \ . shellescape(s:Python()) . ' -m pydoc ' . shellescape(mot) . ' 2>&1')
  call maconf#bulle('pydoc ' . mot, sortie)
endfunction

nnoremap <buffer> <silent> K :call <SID>Doc()<CR>
nnoremap <buffer> <silent> <leader>cs :TestFunc<CR>

" --------------------------------------------------------------
" 5. Paramètres cohérents
" --------------------------------------------------------------
" "self, a, b=1, *args, c: int = 2, **kw" -> [a, b, args, c, kw]
function! s:Noms(liste) abort
  let noms = map(maconf#morceaux(a:liste), 'matchstr(v:val, ''^\*\{0,2}\zs\h\w*'')')
  return filter(noms, 'v:val !~# ''^\%(self\|cls\)\=$''')
endfunction

" Corps : toutes les lignes plus indentées que le def
function! s:Fonctions() abort
  let res = []
  let fin = line('$')
  for l in range(1, fin)
    let texte = getline(l)
    if texte !~# '^\s*\%(async\s\+\)\=def\s\+\h\w*\s*('
      continue
    endif
    let indent = indent(l)
    let s = l
    let sig = texte
    while s < fin && maconf#parenthese(sig, match(sig, '('))[1] < 0
      let s += 1
      let sig .= ' ' . getline(s)
    endwhile
    let e = s
    while e < fin && (getline(e + 1) =~# '^\s*$' || indent(e + 1) > indent)
      let e += 1
    endwhile
    call add(res, [l, s, e, s:Noms(maconf#parenthese(sig, match(sig, '('))[0])])
  endfor
  return res
endfunction

" ni argument nommé d'un appel : f(p=1) (sauf dans la signature)
function! s:Exclure(texte, deb, fin, signature) abort
  return !a:signature && a:texte[a:fin :] =~# '^=[^=]'
endfunction

let b:maconf_parametres = [function('s:Fonctions'), function('s:Exclure')]

" --------------------------------------------------------------
" 6. Annulation (si le type de fichier change)
" --------------------------------------------------------------
let b:undo_ftplugin = (empty(get(b:, 'undo_ftplugin', '')) ? '' : b:undo_ftplugin . ' | ')
      \ . 'setlocal expandtab< tabstop< shiftwidth< softtabstop< colorcolumn<'
      \ . ' foldmethod< foldnestmax< commentstring<'
      \ . ' | silent! nunmap <buffer> K| silent! nunmap <buffer> <leader>cs|'
      \ . ' ' . join(map(['Lint', 'Format', 'Run', 'Build', 'Test', 'TestPkg', 'TestFunc'],
      \   '"silent! delcommand -buffer " . v:val'), ' | ')
      \ . ' | unlet! b:did_maconf_ftplugin b:maconf_parametres'
