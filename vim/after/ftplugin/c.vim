" ==============================================================
"  after/ftplugin/c.vim : réglages et commandes pour le C (norme 42)
"  Analyse : norminette, puis le compilateur. Tout est local au buffer.
" ==============================================================
if exists('b:did_maconf_ftplugin')
  finish
endif
let b:did_maconf_ftplugin = 1

" --------------------------------------------------------------
" 1. Options (norme 42 : tabulations de 4, 80 colonnes)
" --------------------------------------------------------------
setlocal noexpandtab tabstop=4 shiftwidth=4 softtabstop=0
setlocal cindent cinoptions=:0,l1,g0,t0,(0,W4
setlocal colorcolumn=81 commentstring=/*\ %s\ */

" --------------------------------------------------------------
" 2. Outils
" --------------------------------------------------------------
" Racine du projet : dossier du Makefile ou du .git le plus proche
function! s:Racine() abort
  return maconf#racine(['Makefile', '.git'])
endfunction

" -I pour le dossier du fichier, la racine et les dossiers d'en-têtes
" habituels (include, includes, inc), y compris dans les sous-dossiers
" directs (par exemple libft/includes)
function! s:Includes() abort
  let racine = s:Racine()
  let dossiers = [expand('%:p:h'), racine]
  for nom in ['include', 'includes', 'inc']
    call extend(dossiers, glob(racine . '/' . nom, 1, 1))
    call extend(dossiers, glob(racine . '/*/' . nom, 1, 1))
  endfor
  return join(map(uniq(sort(filter(dossiers, 'isdirectory(v:val)'))),
        \ '"-I" . shellescape(v:val)'), ' ')
endfunction

let s:efm_cc = '%-GIn file included%.%#,%-Gmake%.%#,%f:%l:%c: %m,%f:%l: %m,%-G%.%#'

" norminette n'a pas le format fichier:ligne:colonne : on la lit nous-mêmes
"   carte.c: Error!
"   Error: TOO_FEW_TAB   (line:   5, col:   1):	Missing tabs for indent level
function! s:AnalyseNorminette(lignes, dir) abort
  let items = []
  let fichier = ''
  for brut in a:lignes
    let l = substitute(brut, '\e\[[0-9;]*m', '', 'g')
    let m = matchlist(l, '^\(.\{-}\): \(Error\|OK\)!')
    if !empty(m)
      let fichier = m[1] =~# '^/' ? m[1] : a:dir . '/' . m[1]
      continue
    endif
    let m = matchlist(l, '^\s*\(Error\|Notice\):\s*\(\S\+\)\s*(line:\s*\(\d\+\),\s*col:\s*\(\d\+\)):\s*\(.*\)$')
    if !empty(m) && !empty(fichier)
      call add(items, {'filename': fichier, 'lnum': str2nr(m[3]), 'col': str2nr(m[4]),
            \ 'type': m[1] ==# 'Error' ? 'E' : 'W',
            \ 'text': '[norminette] ' . m[2] . ' ' . trim(m[5]), 'valid': 1})
    endif
  endfor
  return items
endfunction

function! s:EtapeNorminette() abort
  return {'outil': 'norminette', 'requis': 'norminette',
        \ 'cmd': 'norminette ' . shellescape(expand('%:t')), 'dir': expand('%:p:h'),
        \ 'analyse': function('s:AnalyseNorminette')}
endfunction

" Makefile le plus proche (dossier du fichier puis parents), ou ''
function! s:Makefile() abort
  let m = findfile('Makefile', expand('%:p:h') . ';')
  return empty(m) ? '' : fnamemodify(m, ':p:h')
endfunction

" --------------------------------------------------------------
" 3. Commandes uniformes
" --------------------------------------------------------------
" :Lint : norminette, puis cc -Wall -Wextra -Werror -fsyntax-only
function! s:Lint() abort
  call maconf#etapes('Lint C', [
        \ s:EtapeNorminette(),
        \ {'outil': 'cc', 'requis': 'cc',
        \  'cmd': 'cc -Wall -Wextra -Werror -fsyntax-only ' . s:Includes() . ' '
        \       . shellescape(expand('%:p')),
        \  'dir': expand('%:p:h'), 'efm': s:efm_cc},
        \ ])
endfunction

" :Build : make s'il y a un Makefile, sinon compile le fichier seul
function! s:Build() abort
  let mk = s:Makefile()
  if !empty(mk)
    call maconf#etapes('Build C', [{'outil': 'make', 'requis': 'make', 'cmd': 'make',
          \ 'dir': mk, 'efm': s:efm_cc}])
  else
    call maconf#etapes('Build C', [{'outil': 'cc', 'requis': 'cc',
          \ 'cmd': 'cc -Wall -Wextra -Werror -c ' . s:Includes() . ' '
          \      . shellescape(expand('%:p')) . ' -o /dev/null',
          \ 'dir': expand('%:p:h'), 'efm': s:efm_cc}])
  endif
endfunction

" :Run : compile le fichier seul, puis l'exécute
function! s:Run(args) abort
  silent! update
  let sortie = '/tmp/maconf_run_' . $USER
  execute '!cc -Wall -Wextra -Werror ' . escape(s:Includes(), '%#') . ' '
        \ . shellescape(expand('%:p'), 1) . ' -o ' . sortie . ' && ' . sortie
        \ . (empty(a:args) ? '' : ' ' . a:args)
endfunction

" :Test : make test, si le Makefile a une cible test
function! s:Test() abort
  let mk = s:Makefile()
  if empty(mk) || empty(filter(readfile(mk . '/Makefile'), 'v:val =~# ''^test\s*:'''))
    call maconf#avertir('Pas de cible « test » dans le Makefile')
    return
  endif
  silent! update
  call maconf#terminal('bas', mk, 'make test')
endfunction

command! -buffer Lint   call s:Lint()
command! -buffer Format call maconf#formater(executable('c_formatter_42') ? 'c_formatter_42' : '',
      \ 'c_formatter_42 introuvable (voir le README)')
command! -buffer -nargs=* Run call s:Run(<q-args>)
command! -buffer Build  call s:Build()
command! -buffer Test   call s:Test()
command! -buffer Norm   call maconf#etapes('norminette', [s:EtapeNorminette()])

nnoremap <buffer> <silent> <leader>cn :Norm<CR>

" --------------------------------------------------------------
" 4. Paramètres cohérents
" --------------------------------------------------------------
" "int a, char **argv, void (*f)(int)" -> [a, argv, f] ; "void" -> []
function! s:Noms(liste) abort
  let noms = []
  for item in maconf#morceaux(a:liste)
    if item =~# '^\s*void\s*$' || item =~# '\.\.\.'
      continue
    elseif item =~# '('
      call add(noms, matchstr(item, '(\s*\*\s*\zs\h\w*'))
    else
      call add(noms, matchstr(item, '\h\w*\ze\s*\%(\[[^]]*\]\s*\)*$'))
    endif
  endfor
  return filter(noms, '!empty(v:val)')
endfunction

" Définition en colonne 1, « { » en fin de signature ou à la ligne
" suivante, corps jusqu'au « } » en colonne 1
function! s:Fonctions() abort
  let res = []
  let [l, fin] = [1, line('$')]
  while l <= fin
    let texte = getline(l)
    if texte !~# '^\h.*\<\h\w*\s*(' || texte =~# '^\s*#' || texte =~# ';\s*$'
          \ || texte =~# '^\%(typedef\|struct\|enum\|union\)\>.*{\s*$'
      let l += 1
      continue
    endif
    let s = l
    let sig = texte
    while s < fin && maconf#parenthese(sig, match(sig, '('))[1] < 0
      let s += 1
      let sig .= ' ' . getline(s)
    endwhile
    let ouvre = sig =~# '{\s*$' ? s : (getline(s + 1) =~# '^{' ? s + 1 : 0)
    if !ouvre
      let l = s + 1
      continue
    endif
    let e = ouvre
    while e < fin && getline(e) !~# '^}'
      let e += 1
    endwhile
    call add(res, [l, s, e, s:Noms(maconf#parenthese(sig, match(sig, '('))[0])])
    let l = e + 1
  endwhile
  return res
endfunction

" ni champ via un pointeur : x->p
function! s:Exclure(texte, deb, fin, signature) abort
  return a:deb > 1 && a:texte[a:deb - 2 : a:deb - 1] ==# '->'
endfunction

let b:maconf_parametres = [function('s:Fonctions'), function('s:Exclure')]

" --------------------------------------------------------------
" 5. Annulation (si le type de fichier change)
" --------------------------------------------------------------
let b:undo_ftplugin = (empty(get(b:, 'undo_ftplugin', '')) ? '' : b:undo_ftplugin . ' | ')
      \ . 'setlocal expandtab< tabstop< shiftwidth< softtabstop< cindent<'
      \ . ' cinoptions< colorcolumn< commentstring<'
      \ . ' | silent! nunmap <buffer> <leader>cn|'
      \ . ' ' . join(map(['Lint', 'Format', 'Run', 'Build', 'Test', 'Norm'],
      \   '"silent! delcommand -buffer " . v:val'), ' | ')
      \ . ' | unlet! b:did_maconf_ftplugin b:maconf_parametres'
