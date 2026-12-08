" ==============================================================
"  after/ftplugin/go.vim : réglages et commandes pour le Go
"  Chargé par Vim à l'ouverture de chaque fichier .go, après le
"  ftplugin livré avec Vim. Tout est local au buffer.
" ==============================================================
if exists('b:did_maconf_ftplugin')
  finish
endif
let b:did_maconf_ftplugin = 1

" --------------------------------------------------------------
" 1. Options
" --------------------------------------------------------------
" Tabulations (comme gofmt), repère à 80 colonnes, et seuls les
" commentaires reviennent à la ligne tout seuls à 80 colonnes.
setlocal noexpandtab tabstop=4 shiftwidth=4 softtabstop=0
setlocal colorcolumn=81 textwidth=80 formatoptions=cqrj
setlocal commentstring=//\ %s

" --------------------------------------------------------------
" 2. Outils
" --------------------------------------------------------------
" Racine du module : le dossier du go.mod le plus proche
function! s:Racine() abort
  return maconf#racine(['go.mod'])
endfunction

" Formateur : g:go_fmt_cmd s'il est défini, sinon goimports, sinon gofmt
function! s:Formateur() abort
  let force = get(g:, 'go_fmt_cmd', '')
  if !empty(force) && executable(force)
    return force
  endif
  return executable('goimports') ? 'goimports'
        \ : executable('gofmt') ? 'gofmt' : ''
endfunction

" Le détecteur de courses (-race) a besoin de cgo et d'un compilateur C
function! s:Race() abort
  if !exists('g:maconf_go_race')
    let cgo = trim(system('go env CGO_ENABLED 2>/dev/null'))
    let g:maconf_go_race = cgo ==# '1' && (executable('gcc') || executable('cc'))
  endif
  return g:maconf_go_race ? ' -race' : ''
endfunction

let s:efm_go = 'vet: %f:%l:%c: %m,%f:%l:%c: %m,%f:%l: %m,%-G%.%#'

" gofmt -l : une ligne par fichier mal formaté, ou une erreur de syntaxe
function! s:AnalyseGofmt(lignes, dir) abort
  let items = []
  for l in a:lignes
    let m = matchlist(l, '^\(.\{-}\):\(\d\+\):\(\d\+\): \(.*\)$')
    if !empty(m)
      call add(items, {'filename': a:dir . '/' . m[1], 'lnum': str2nr(m[2]),
            \ 'col': str2nr(m[3]), 'text': '[gofmt] ' . m[4], 'valid': 1})
    elseif l =~# '\.go$'
      call add(items, {'filename': a:dir . '/' . l, 'lnum': 1,
            \ 'text': '[gofmt] fichier mal formaté (Espace+cf, ou :w avec le formatage auto)',
            \ 'valid': 1})
    endif
  endfor
  return items
endfunction

" --------------------------------------------------------------
" 3. Commandes uniformes
" --------------------------------------------------------------
" :Lint : gofmt, go vet, puis golangci-lint (sinon staticcheck)
function! s:Lint() abort
  let dir = s:Racine()
  let etapes = [
        \ {'outil': 'gofmt', 'requis': 'gofmt', 'cmd': 'gofmt -l .', 'dir': dir,
        \  'analyse': function('s:AnalyseGofmt')},
        \ {'outil': 'go vet', 'requis': 'go', 'cmd': 'go vet ./...', 'dir': dir,
        \  'efm': s:efm_go},
        \ ]
  if executable('golangci-lint')
    call add(etapes, {'outil': 'golangci-lint', 'cmd': 'golangci-lint run ./...',
          \ 'dir': dir, 'efm': s:efm_go})
  elseif executable('staticcheck')
    call add(etapes, {'outil': 'staticcheck', 'cmd': 'staticcheck ./...',
          \ 'dir': dir, 'efm': s:efm_go})
  else
    call add(etapes, {'outil': 'golangci-lint / staticcheck', 'requis': 'golangci-lint',
          \ 'cmd': '', 'dir': dir})
  endif
  call maconf#etapes('Lint Go', etapes)
endfunction

function! s:Build() abort
  call maconf#etapes('Build Go', [{'outil': 'go build', 'requis': 'go',
        \ 'cmd': 'go build ./...', 'dir': s:Racine(), 'efm': s:efm_go}])
endfunction

function! s:Run(args) abort
  silent! update
  execute '!cd ' . shellescape(expand('%:p:h'), 1) . ' && go run .'
        \ . (empty(a:args) ? '' : ' ' . a:args)
endfunction

" Tests dans un terminal en bas, qui reste ouvert pour lire le résultat
function! s:Test(portee) abort
  if !executable('go')
    call maconf#avertir('go introuvable')
    return
  endif
  silent! update
  if a:portee ==# 'module'
    call maconf#terminal('bas', s:Racine(), 'go test' . s:Race() . ' ./...')
  else
    call maconf#terminal('bas', expand('%:p:h'), 'go test' . s:Race() . ' .')
  endif
endfunction

" Espace+cs : le test (ou benchmark) qui contient le curseur
function! s:TestSousCurseur() abort
  let l = search('^func \%(Test\|Benchmark\|Fuzz\|Example\)\w*', 'bcnW')
  if !l
    call maconf#avertir('Aucune fonction de test au-dessus du curseur')
    return
  endif
  silent! update
  let nom = matchstr(getline(l), '^func \zs\w\+')
  let filtre = nom =~# '^Benchmark'
        \ ? "-run '^$' -bench '^" . nom . "$'" : "-run '^" . nom . "$'"
  call maconf#terminal('bas', expand('%:p:h'), 'go test' . s:Race() . ' -v ' . filtre . ' .')
endfunction

" Espace+ca : passer de carte.go à carte_test.go, et inversement
function! s:Alterner() abort
  let f = expand('%:p')
  let autre = f =~# '_test\.go$' ? substitute(f, '_test\.go$', '.go', '')
        \ : substitute(f, '\.go$', '_test.go', '')
  execute 'edit ' . fnameescape(autre)
endfunction

" Espace+cv : couverture des tests du package dans la marge (▌ vert :
" lignes exécutées par les tests, ▌ rouge : jamais). Encore une fois : efface.
function! s:Couverture() abort
  let dir = expand('%:p:h')
  let buffers = filter(getbufinfo({'bufloaded': 1}),
        \ 'v:val.name =~# ''\.go$'' && fnamemodify(v:val.name, '':h'') ==# dir')
  if get(b:, 'maconf_couverture', 0)
    for info in buffers
      call sign_unplace('maconf_couverture', {'buffer': info.bufnr})
      call setbufvar(info.bufnr, 'maconf_couverture', 0)
    endfor
    echo 'Couverture effacée'
    return
  endif
  if !executable('go')
    call maconf#avertir('go introuvable')
    return
  endif
  silent! update
  echo 'Couverture : go test…'
  redraw
  let profil = tempname()
  let [lignes, code] = maconf#executer('go test -coverprofile=' . shellescape(profil) . ' .', dir)
  let blocs = filereadable(profil) ? readfile(profil)[1:] : []
  call delete(profil)
  if code || empty(blocs)
    call setqflist([], ' ', {'title': 'Couverture',
          \ 'items': maconf#analyser(lignes, s:efm_go, 'go test', dir)})
    if empty(getqflist())
      call setqflist([], ' ', {'title': 'Couverture', 'items': map(lignes[:9],
            \ '{"text": "[go test] " . v:val, "valid": 0}')})
    endif
    call maconf#quickfix('Couverture')
    return
  endif
  call sign_define('MaconfCouvert', {'text': '▌', 'texthl': 'SignAjout'})
  call sign_define('MaconfNonCouvert', {'text': '▌', 'texthl': 'SignSuppr'})
  " exemple.com/m/pkg/calc.go:3.24,5.2 1 1 : lignes 3 à 5, exécutées 1 fois
  let par_fichier = {}
  for b in blocs
    let m = matchlist(b, '^\(.*\):\(\d\+\)\.\d\+,\(\d\+\)\.\d\+ \d\+ \(\d\+\)$')
    if empty(m)
      continue
    endif
    let lignes_f = get(par_fichier, fnamemodify(m[1], ':t'), {})
    for l in range(str2nr(m[2]), str2nr(m[3]))
      " une ligne partagée par deux blocs : « non couverte » l'emporte
      let lignes_f[l] = get(lignes_f, l, 1) && str2nr(m[4]) > 0
    endfor
    let par_fichier[fnamemodify(m[1], ':t')] = lignes_f
  endfor
  for info in buffers
    call sign_unplace('maconf_couverture', {'buffer': info.bufnr})
    let lignes_f = get(par_fichier, fnamemodify(info.name, ':t'), {})
    call sign_placelist(map(keys(lignes_f), {_, l -> {'buffer': info.bufnr,
          \ 'group': 'maconf_couverture', 'lnum': str2nr(l), 'priority': 10,
          \ 'name': lignes_f[l] ? 'MaconfCouvert' : 'MaconfNonCouvert'}}))
    call setbufvar(info.bufnr, 'maconf_couverture', 1)
  endfor
  let taux = matchstr(join(lignes), 'coverage: \zs[0-9.]\+%')
  echo 'Couverture du package : ' . (empty(taux) ? '?' : taux) . ' (Espace+cv pour effacer)'
endfunction

" --- gopls (sans plugin : sa ligne de commande) ---
" Position du curseur pour gopls : fichier:ligne:colonne (colonne en
" octets, comme col() de Vim). Le fichier est enregistré avant : gopls
" lit le disque.
function! s:Position() abort
  silent! update
  return shellescape(expand('%:p') . ':' . line('.') . ':' . col('.'))
endfunction

function! s:Gopls(args) abort
  echo 'gopls…'
  redraw
  let sortie = systemlist('cd ' . shellescape(expand('%:p:h')) . ' && gopls ' . a:args . ' 2>&1')
  echo ''
  return [sortie, v:shell_error]
endfunction

" gd : aller à la définition (sans gopls : le gd de Vim, dans le fichier)
function! s:Definition() abort
  if !executable('gopls')
    normal! gd
    return
  endif
  let [sortie, code] = s:Gopls('definition ' . s:Position())
  let m = matchlist(get(sortie, 0, ''), '^\(.\{-}\):\(\d\+\):\(\d\+\)')
  if code || empty(m)
    call maconf#avertir('gopls : ' . substitute(get(sortie, 0, 'pas de définition'), '^gopls: ', '', ''))
    return
  endif
  normal! m'
  if fnamemodify(m[1], ':p') !=# expand('%:p')
    execute 'edit ' . fnameescape(m[1])
  endif
  call cursor(str2nr(m[2]), str2nr(m[3]))
endfunction

" gr : toutes les utilisations (déclaration comprise) dans la quickfix
function! s:References() abort
  if !executable('gopls')
    call maconf#avertir('gopls introuvable : go install golang.org/x/tools/gopls@latest')
    return
  endif
  let mot = expand('<cword>')
  let [sortie, code] = s:Gopls('references -d ' . s:Position())
  let items = []
  for l in code ? [] : sortie
    let m = matchlist(l, '^\(.\{-}\):\(\d\+\):\(\d\+\)')
    if !empty(m)
      let texte = get(readfile(m[1], '', str2nr(m[2])), -1, '')
      call add(items, {'filename': m[1], 'lnum': str2nr(m[2]), 'col': str2nr(m[3]),
            \ 'text': trim(texte), 'valid': 1})
    endif
  endfor
  if code
    call maconf#avertir('gopls : ' . substitute(get(sortie, 0, 'erreur'), '^gopls: ', '', ''))
    return
  endif
  call setqflist([], ' ', {'title': 'Références de ' . mot, 'items': sort(items,
        \ {a, b -> a.filename ==# b.filename ? a.lnum - b.lnum : a.filename ># b.filename ? 1 : -1})})
  call maconf#quickfix('Références de ' . mot)
endfunction

" Espace+cR ou :Rename [nom] : renommer partout (fichiers réécrits par
" gopls, puis relus). Refusé si un autre buffer Go n'est pas enregistré.
function! s:Renommer(nom) abort
  if !executable('gopls')
    call maconf#avertir('gopls introuvable : go install golang.org/x/tools/gopls@latest')
    return
  endif
  let autres = filter(getbufinfo({'bufmodified': 1}),
        \ 'v:val.name =~# ''\.go$'' && v:val.bufnr != bufnr(''%'')')
  if !empty(autres)
    call maconf#avertir('Enregistre d''abord : ' . join(map(autres, 'fnamemodify(v:val.name, ":t")'), ', '))
    return
  endif
  let ancien = expand('<cword>')
  let nom = empty(a:nom) ? input('Renommer « ' . ancien . ' » en : ', ancien) : a:nom
  if empty(nom) || nom ==# ancien
    return
  endif
  " -l : gopls liste les fichiers qu'il a réécrits
  let [sortie, code] = s:Gopls('rename -w -l ' . s:Position() . ' ' . shellescape(nom))
  if code
    call maconf#avertir('gopls : ' . substitute(get(sortie, 0, 'erreur'), '^gopls: ', '', ''))
    return
  endif
  let vue = winsaveview()
  silent! checktime
  call winrestview(vue)
  echo '« ' . ancien . ' » renommé en « ' . nom . ' » (' . len(sortie) . ' fichier(s) modifié(s))'
endfunction

" :StructTags [clé] : ajoute `clé:"nom"` (json par défaut) aux champs
" exportés de la struct qui contient le curseur. Nom en snake_case :
" UserID -> user_id. Laissés tels quels : champs déjà tagués pour cette
" clé, champs intégrés, lignes à plusieurs noms (A, B int).
function! s:SnakeCase(nom) abort
  let s = substitute(a:nom, '\(\l\|\d\)\(\u\)', '\1_\2', 'g')
  let s = substitute(s, '\(\u\)\(\u\l\)', '\1_\2', 'g')
  return tolower(s)
endfunction

function! s:StructTags(cle) abort
  let cle = empty(a:cle) ? 'json' : a:cle
  let vue = winsaveview()
  call cursor(line('.'), col('$'))
  let debut = search('\<struct\s*{\s*$', 'bcW')
  " sur l'accolade : searchpair trouve celle qui la ferme
  let fin = debut && search('{', 'W') ? searchpair('{', '', '}', 'nW') : 0
  call winrestview(vue)
  if !debut || fin < line('.')
    call maconf#avertir('Le curseur n''est pas dans une struct')
    return
  endif
  let n = 0
  let profondeur = 0
  for l in range(debut + 1, fin - 1)
    let texte = getline(l)
    if profondeur == 0
      " Nom Type `tags` // commentaire
      let m = matchlist(texte, '^\(\s*\)\(\u\w*\)\s\+\([^`/ \t][^`]\{-}\)\s*\(`[^`]*`\)\=\(\s*//.*\)\=$')
      " (une struct imbriquée, « Champ struct { », n'est pas tagué)
      if !empty(m) && m[3] !~# '{\s*$'
        let tag = cle . ':"' . s:SnakeCase(m[2]) . '"'
        " le début de la ligne garde son alignement (nom, type)
        let avant = substitute(texte, '\s*\%(`[^`]*`\)\=\s*\%(//.*\)\=$', '', '')
        let commentaire = empty(m[5]) ? '' : ' ' . trim(m[5])
        if empty(m[4])
          call setline(l, avant . ' `' . tag . '`' . commentaire)
          let n += 1
        elseif m[4] !~# '[` ]' . cle . ':"'
          call setline(l, avant . ' ' . m[4][:-2] . ' ' . tag . '`' . commentaire)
          let n += 1
        endif
      endif
    endif
    let profondeur += len(substitute(texte, '[^{]', '', 'g')) - len(substitute(texte, '[^}]', '', 'g'))
  endfor
  echo n . ' champ(s) tagué(s) avec « ' . cle . ' »'
        \ . (get(g:, 'go_fmt_on_save', 1) ? ' (alignés à l''enregistrement)' : '')
endfunction

command! -buffer Lint    call s:Lint()
command! -buffer Format  call maconf#formater(s:Formateur(), 'Ni goimports ni gofmt trouvé')
command! -buffer -nargs=* Run call s:Run(<q-args>)
command! -buffer Build   call s:Build()
command! -buffer Test    call s:Test('module')
command! -buffer TestPkg call s:Test('package')
command! -buffer TestFunc call s:TestSousCurseur()
command! -buffer Alt     call s:Alterner()
command! -buffer Cover   call s:Couverture()
command! -buffer Refs    call s:References()
command! -buffer -nargs=? Rename call s:Renommer(<q-args>)
command! -buffer -nargs=? StructTags call s:StructTags(<q-args>)

" --------------------------------------------------------------
" 4. gofmt à l'enregistrement
" --------------------------------------------------------------
function! s:FmtAuto() abort
  let cmd = s:Formateur()
  if !get(g:, 'go_fmt_on_save', 1) || empty(cmd)
    return
  endif
  let err = maconf#filtre(cmd, 1)
  if !empty(err)
    " affiché après le message « written » de Vim, sinon il l'écraserait
    let s:fmt_err = split(cmd)[0] . ' : ' . err
    call timer_start(10, function('s:FmtErreur'))
  endif
endfunction

function! s:FmtErreur(...) abort
  call maconf#avertir(s:fmt_err)
endfunction

function! s:BasculerFmt() abort
  let g:go_fmt_on_save = !get(g:, 'go_fmt_on_save', 1)
  echo 'Formatage Go à l''enregistrement : '
        \ . (g:go_fmt_on_save ? 'activé' : 'désactivé')
endfunction

augroup maconf_go_buffer
  autocmd! * <buffer>
  autocmd BufWritePre <buffer> call s:FmtAuto()
augroup END

" --------------------------------------------------------------
" 5. Documentation et raccourcis
" --------------------------------------------------------------
" K : go doc du mot sous le curseur (point compris : fmt.Sprintf), lancé
" depuis le dossier du fichier pour trouver les symboles du package
function! s:Doc() abort
  let isk = &l:iskeyword
  setlocal iskeyword+=.
  let mot = expand('<cword>')
  let &l:iskeyword = isk
  let mot = substitute(mot, '^\.\+\|\.\+$', '', 'g')
  if empty(mot)
    return
  endif
  let sortie = systemlist('cd ' . shellescape(expand('%:p:h')) . ' && go doc '
        \ . shellescape(mot) . ' 2>&1')
  if exists('*popup_atcursor')
    call popup_atcursor(sortie, {
          \ 'title': ' go doc ' . mot . ' ',
          \ 'border': [], 'padding': [0, 1, 0, 1],
          \ 'borderchars': ['─', '│', '─', '│', '╭', '╮', '╯', '╰'],
          \ 'maxheight': 25, 'maxwidth': 90, 'scrollbar': 1,
          \ 'highlight': 'Pmenu', 'borderhighlight': ['PopupBorder'],
          \ })
  else
    echo join(sortie, "\n")
  endif
endfunction

" Mange l'espace qui a déclenché une abréviation (voir :help abbreviations)
function! s:MangerEspace() abort
  let c = nr2char(getchar(0))
  return c =~# '\s' ? '' : c
endfunction

nnoremap <buffer> <silent> K :call <SID>Doc()<CR>
nnoremap <buffer> <silent> <leader>cs :TestFunc<CR>
nnoremap <buffer> <silent> <leader>ca :Alt<CR>
nnoremap <buffer> <silent> <leader>uf :call <SID>BasculerFmt()<CR>
nnoremap <buffer> <silent> <leader>cv :Cover<CR>
nnoremap <buffer> <silent> gd :call <SID>Definition()<CR>
nnoremap <buffer> <silent> gr :Refs<CR>
nnoremap <buffer> <silent> <leader>cR :Rename<CR>
" iferr + Espace : bloc if err != nil { return err }
inoreabbrev <buffer> <silent> iferr if err != nil {<CR>return err<CR>}<Up><End><C-R>=<SID>MangerEspace()<CR>

" --------------------------------------------------------------
" 6. Paramètres cohérents
" --------------------------------------------------------------
" "a, b int" -> [a, b] ; "int, string" (types seuls) -> []
function! s:Noms(liste) abort
  let items = maconf#morceaux(a:liste)
  if empty(filter(copy(items), 'v:val =~# ''^\h\w*\s\+\S'''))
    return []
  endif
  return filter(map(items, 'matchstr(v:val, ''^\h\w*'')'), 'v:val !=# "_"')
endfunction

" Chaque fonction : [début, fin de signature, fin du corps, noms]
function! s:Fonctions() abort
  let res = []
  let [l, fin] = [1, line('$')]
  while l <= fin
    if getline(l) !~# '^func\>'
      let l += 1
      continue
    endif
    let s = l
    while s < fin && getline(s) !~# '[{}]\s*$'
      let s += 1
    endwhile
    let sig = join(getline(l, s), ' ')
    " gofmt ferme une fonction par "}" en colonne 1 (ou sur la même ligne)
    let e = s
    if getline(s) !~# '}\s*$'
      while e < fin && getline(e) !~# '^}'
        let e += 1
      endwhile
    endif
    let noms = []
    let i = matchend(sig, '^func\s*')
    if sig[i] ==# '('
      let [recepteur, i] = maconf#parenthese(sig, i)
      call extend(noms, s:Noms(recepteur))
    endif
    let i = match(sig, '(', i)
    if i >= 0
      let [params, i] = maconf#parenthese(sig, i)
      call extend(noms, s:Noms(params))
      let j = matchend(sig, '^\s*(', i)   " résultats nommés
      if j >= 0
        call extend(noms, s:Noms(maconf#parenthese(sig, j - 1)[0]))
      endif
    endif
    call add(res, [l, s, e, noms])
    let l = e + 1
  endwhile
  return res
endfunction

" ni clé de littéral : {c: 1}
function! s:Exclure(texte, deb, fin, signature) abort
  return a:texte[a:fin :] =~# '^\s*:\%([^=]\|$\)'
endfunction

let b:maconf_parametres = [function('s:Fonctions'), function('s:Exclure')]

" --------------------------------------------------------------
" 7. Annulation (si le type de fichier change)
" --------------------------------------------------------------
let b:undo_ftplugin = (empty(get(b:, 'undo_ftplugin', '')) ? '' : b:undo_ftplugin . ' | ')
      \ . 'setlocal expandtab< tabstop< shiftwidth< softtabstop< colorcolumn<'
      \ . ' textwidth< formatoptions< commentstring<'
      \ . ' | silent! nunmap <buffer> K| silent! nunmap <buffer> <leader>cs|'
      \ . ' silent! nunmap <buffer> <leader>ca| silent! nunmap <buffer> <leader>uf|'
      \ . ' silent! nunmap <buffer> <leader>cv| silent! nunmap <buffer> gd|'
      \ . ' silent! nunmap <buffer> gr| silent! nunmap <buffer> <leader>cR|'
      \ . ' silent! iunabbrev <buffer> iferr|'
      \ . ' execute "autocmd! maconf_go_buffer * <buffer>"'
      \ . ' | ' . join(map(['Lint', 'Format', 'Run', 'Build', 'Test', 'TestPkg',
      \   'TestFunc', 'Alt', 'Cover', 'Refs', 'Rename', 'StructTags'], '"silent! delcommand -buffer " . v:val'), ' | ')
      \ . ' | unlet! b:did_maconf_ftplugin b:maconf_parametres'
