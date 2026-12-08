" ==============================================================
"  autoload/maconf.vim : fonctions partagées par conf/*.vim et les
"  fichiers par langage (after/ftplugin/*.vim). Vim ne charge ce
"  fichier qu'au premier appel d'une fonction maconf#…
"  Les fonctions propres à un thème de conf/ sont dans maconf/.
" ==============================================================

" --------------------------------------------------------------
" 1. Dossiers
" --------------------------------------------------------------
" Premier dossier, en remontant depuis celui du fichier, qui contient
" l'un des marqueurs (fichier ou dossier). Sinon : le dossier du fichier.
function! maconf#racine(marqueurs) abort
  let depart = expand('%:p:h')
  if empty(depart) || !isdirectory(depart)
    let depart = getcwd()
  endif
  for m in a:marqueurs
    let f = findfile(m, depart . ';')
    if !empty(f)
      return fnamemodify(f, ':p:h')
    endif
    let d = finddir(m, depart . ';')
    if !empty(d)
      " ':p' ajoute un « / » final à un dossier : ':h' l'enlève, ':h' remonte
      return fnamemodify(d, ':p:h:h')
    endif
  endfor
  return depart
endfunction

" Dossier du fichier courant, sinon le dossier de travail
function! maconf#dossier() abort
  let dir = expand('%:p:h')
  return &buftype ==# '' && isdirectory(dir) ? dir : getcwd()
endfunction

" --------------------------------------------------------------
" 2. Formatage du buffer par un filtre externe
" --------------------------------------------------------------
" Ne modifie rien en cas d'erreur ; renvoie le message d'erreur, ou ''.
function! maconf#filtre(cmd, joindre_undo) abort
  let avant = getline(1, '$')
  let sortie = systemlist(a:cmd, avant)
  if v:shell_error
    return substitute(get(sortie, 0, 'erreur inconnue'), '^<standard input>', 'ligne', '')
  endif
  if sortie ==# avant
    return ''
  endif
  let vue = winsaveview()
  if a:joindre_undo
    silent! undojoin
  endif
  call setline(1, sortie)
  if line('$') > len(sortie)
    silent execute (len(sortie) + 1) . ',$delete _'
  endif
  call winrestview(vue)
  return ''
endfunction

" :Format commun : cmd vide = pas de formateur, avec un message
function! maconf#formater(cmd, absent) abort
  if empty(a:cmd)
    call maconf#avertir(a:absent)
    return
  endif
  let tick = b:changedtick
  let err = maconf#filtre(a:cmd, 0)
  if !empty(err)
    call maconf#erreur('Formateur en erreur : ' . err)
  elseif b:changedtick == tick
    echo 'Déjà formaté'
  else
    echo 'Formaté avec ' . split(a:cmd)[0]
  endif
endfunction

" --------------------------------------------------------------
" 3. Messages
" --------------------------------------------------------------
function! maconf#avertir(msg) abort
  echohl WarningMsg | echomsg a:msg | echohl None
endfunction

function! maconf#erreur(msg) abort
  echohl ErrorMsg | echomsg a:msg | echohl None
endfunction

" Bulle près du curseur (documentation), sinon un simple echo
function! maconf#bulle(titre, lignes) abort
  if exists('*popup_atcursor')
    call popup_atcursor(a:lignes, {
          \ 'title': ' ' . a:titre . ' ',
          \ 'border': [], 'padding': [0, 1, 0, 1],
          \ 'borderchars': ['─', '│', '─', '│', '╭', '╮', '╯', '╰'],
          \ 'maxheight': 25, 'maxwidth': 90, 'scrollbar': 1,
          \ 'highlight': 'Pmenu', 'borderhighlight': ['PopupBorder'],
          \ })
  else
    echo join(a:lignes, "\n")
  endif
endfunction

" Commande uniforme qui n'existe pas pour ce type de fichier
function! maconf#absent(commande) abort
  let ft = empty(&filetype) ? 'ce fichier' : '« ' . &filetype . ' »'
  call maconf#avertir(':' . a:commande . ' n''est pas défini pour ' . ft)
endfunction

" --------------------------------------------------------------
" 4. Quickfix
" --------------------------------------------------------------
" Ouvre la quickfix s'il y a des entrées valides, sinon la ferme
" (une sortie d'outil illisible, sans entrée valide, est montrée aussi)
function! maconf#quickfix(titre, ...) abort
  let suite = a:0 && !empty(a:1) ? ' · ' . a:1 : ''
  let tout = getqflist()
  let n = len(filter(copy(tout), 'v:val.valid'))
  if n
    silent botright copen
    wincmd p
    call maconf#avertir(a:titre . ' : ' . n . ' résultat(s) (]q / [q)' . suite)
  elseif !empty(tout)
    silent botright copen
    wincmd p
    call maconf#avertir(a:titre . ' : un outil a échoué, voir sa sortie' . suite)
  else
    cclose
    echo '✔ ' . a:titre . ' : rien à signaler' . suite
  endif
  return n
endfunction

" Analyse des lignes avec un errorformat, depuis le dossier dir (les
" chemins relatifs sont résolus par rapport à lui). Chaque entrée est
" préfixée par le nom de l'outil.
function! maconf#analyser(lignes, efm, outil, dir) abort
  let cwd = getcwd()
  try
    execute 'lcd ' . fnameescape(a:dir)
    let items = getqflist({'lines': a:lignes, 'efm': a:efm}).items
  finally
    execute 'lcd ' . fnameescape(cwd)
  endtry
  call filter(items, 'v:val.valid')
  for it in items
    let it.text = '[' . a:outil . '] ' . substitute(it.text, '^\s\+', '', '')
  endfor
  return items
endfunction

" Lance cmd depuis dir ; renvoie [lignes de sortie, code de retour]
function! maconf#executer(cmd, dir) abort
  let lignes = systemlist('cd ' . shellescape(a:dir) . ' && ' . a:cmd . ' 2>&1')
  return [lignes, v:shell_error]
endfunction

" :Lint et :Build à plusieurs étapes. Chaque étape est un dictionnaire :
"   outil   nom affiché
"   requis  exécutable dont la présence est testée (facultatif)
"   cmd     commande shell (lancée depuis dir)
"   dir     dossier de lancement
"   efm     errorformat, OU analyse : fonction(lignes, dir) -> items
"   apres   fonction appelée après l'étape (facultatif, ex. nettoyage)
" Toutes les entrées vont dans une seule quickfix. Argument facultatif :
" une fonction appelée à la fin, qui renvoie un texte ajouté au message.
function! maconf#etapes(titre, etapes, ...) abort
  silent! update
  let items = []
  let ignores = []
  let faits = []
  for e in a:etapes
    if has_key(e, 'requis') && !executable(e.requis)
      call add(ignores, e.outil)
      continue
    endif
    echo a:titre . ' : ' . e.outil . '…'
    redraw
    let [lignes, code] = maconf#executer(e.cmd, e.dir)
    if has_key(e, 'analyse')
      let trouves = call(e.analyse, [lignes, e.dir])
    else
      let trouves = maconf#analyser(lignes, e.efm, e.outil, e.dir)
    endif
    " un outil qui échoue sans rien qu'on sache lire : on montre sa sortie
    if code && empty(trouves) && !get(e, 'code_ignore', 0)
      let trouves = map(filter(copy(lignes), '!empty(v:val)')[:9],
            \ '{"text": "[' . e.outil . '] " . v:val, "valid": 0}')
    endif
    call extend(items, trouves)
    call add(faits, e.outil)
    if has_key(e, 'apres')
      call call(e.apres, [])
    endif
  endfor
  " pas de doublons (même fichier, même ligne, même message)
  let vus = {}
  let uniques = []
  for it in items
    " bufnr (errorformat) ou filename (analyseurs maison) : l'un des deux
    let fichier = has_key(it, 'filename') ? fnamemodify(it.filename, ':p')
          \ : get(it, 'bufnr', 0) > 0 ? fnamemodify(bufname(it.bufnr), ':p') : ''
    let cle = fichier . ':' . get(it, 'lnum', 0) . ':' . get(it, 'col', 0) . ':'
          \ . substitute(get(it, 'text', ''), '^\[[^]]*\] ', '', '')
    if get(it, 'valid', 0) && has_key(vus, cle)
      continue
    endif
    let vus[cle] = 1
    call add(uniques, it)
  endfor
  call setqflist([], ' ', {'title': a:titre . ' (' . join(faits, ', ') . ')',
        \ 'items': uniques})
  " les mêmes lignes, signalées dans la marge
  call maconf#signes#lint(getqflist())
  let suite = []
  if !empty(ignores)
    call add(suite, join(ignores, ', ') . ' introuvable(s), ignoré(s)')
  endif
  if a:0
    let texte = call(a:1, [])
    if !empty(texte)
      call add(suite, texte)
    endif
  endif
  redraw!
  call maconf#quickfix(a:titre, join(suite, ' · '))
endfunction

" --------------------------------------------------------------
" 5. Terminal
" --------------------------------------------------------------
" Nouveau terminal hors de la barre des buffers. position : 'bas',
" 'vertical' ou 'onglet'. Sans commande : un shell, fermé quand il se
" termine. Avec commande : la fenêtre reste ouverte pour lire la sortie.
function! maconf#terminal(position, dossier, ...) abort
  let opts = {'cwd': a:dossier, 'term_kill': 'term', 'curwin': 1}
  if a:position ==# 'onglet'
    tabnew
  elseif a:position ==# 'vertical'
    botright vnew
  else
    botright new
    resize 12
  endif
  let vide = bufnr('%')
  if a:0
    let buf = term_start([&shell, '-c', a:1], opts)
  else
    let opts.term_finish = 'close'
    let buf = term_start(&shell, opts)
  endif
  setlocal nobuflisted nonumber norelativenumber signcolumn=no nocursorline
  if vide != buf && bufexists(vide) && empty(bufname(vide))
        \ && !getbufvar(vide, '&modified')
    silent! execute 'bwipeout ' . vide
  endif
  return buf
endfunction

" Espace+t : ouvre / ferme toujours le même terminal en bas
function! maconf#basculer_terminal() abort
  let buf = get(g:, 'maconf_terminal', -1)
  if buf > 0 && bufexists(buf) && term_getstatus(buf) =~# 'running'
    let win = bufwinid(buf)
    if win != -1
      execute win_id2win(win) . 'hide'
      return
    endif
    execute 'botright sbuffer ' . buf
    resize 12
    setlocal nobuflisted
    if term_getstatus(buf) =~# 'normal'
      call feedkeys('i', 'n')
    endif
    return
  endif
  let g:maconf_terminal = maconf#terminal('bas', maconf#dossier())
endfunction

" --------------------------------------------------------------
" 6. Paramètres cohérents
" --------------------------------------------------------------
" Chaque ftplugin déclare b:maconf_parametres = [analyseur, exclusion] :
"   analyseur()  -> liste de [début, fin de signature, fin du corps, noms]
"   exclusion(texte, début, fin, dans_signature) -> 1 pour ignorer
" Les noms trouvés sont colorés (XSelf) dans toute la fonction, sauf
" dans les commentaires, les chaînes et après un point.
let s:pas_coloriser = 'comment\|string\|character\|docstring\|doclink\|doccode'
      \ . '\|formatspecifier\|todo\|quotes\|escape'

" Contenu de la parenthèse qui commence à l'indice i de s, et indice suivant
function! maconf#parenthese(s, i) abort
  let prof = 0
  for j in range(a:i, len(a:s) - 1)
    if a:s[j] ==# '('
      let prof += 1
    elseif a:s[j] ==# ')'
      let prof -= 1
      if prof == 0
        return [a:s[a:i + 1 : j - 1], j + 1]
      endif
    endif
  endfor
  return ['', -1]
endfunction

" Découpe "a, b int, c []string" aux virgules de premier niveau
function! maconf#morceaux(liste) abort
  let items = []
  let [prof, debut] = [0, 0]
  for i in range(len(a:liste))
    let ch = a:liste[i]
    if ch =~# '[([{]'
      let prof += 1
    elseif ch =~# '[)\]}]'
      let prof -= 1
    elseif ch ==# ',' && prof == 0
      call add(items, trim(a:liste[debut : i - 1]))
      let debut = i + 1
    endif
  endfor
  call add(items, trim(a:liste[debut :]))
  return filter(items, '!empty(v:val)')
endfunction

function! s:effacer() abort
  for id in get(w:, 'maconf_param_ids', [])
    silent! call matchdelete(id)
  endfor
  let w:maconf_param_ids = []
endfunction

function! maconf#parametres() abort
  let def = get(b:, 'maconf_parametres', [])
  if empty(def) || line('$') > 5000
    if !empty(get(w:, 'maconf_param_ids', []))
      call s:effacer()
      let w:maconf_param_cle = ''
    endif
    return
  endif
  let cle = bufnr('%') . ':' . b:changedtick
  if get(w:, 'maconf_param_cle', '') ==# cle
    return
  endif
  call s:effacer()
  let w:maconf_param_cle = cle
  let [Analyseur, Exclusion] = def
  let positions = []
  for [debut, finsig, fin, noms] in call(Analyseur, [])
    for nom in uniq(sort(copy(noms)))
      let motif = '\C\<' . nom . '\>'
      for lnum in range(debut, fin)
        let texte = getline(lnum)
        let [_, deb, f] = matchstrpos(texte, motif)
        while deb >= 0
          if (deb == 0 || texte[deb - 1] !=# '.')
                \ && !call(Exclusion, [texte, deb, f, lnum <= finsig])
                \ && synIDattr(synID(lnum, deb + 1, 0), 'name') !~? s:pas_coloriser
            call add(positions, [lnum, deb + 1, f - deb])
          endif
          let [_, deb, f] = matchstrpos(texte, motif, f)
        endwhile
      endfor
    endfor
  endfor
  " paquets de 8, priorité -1 : la recherche reste visible par-dessus
  while !empty(positions)
    call add(w:maconf_param_ids, matchaddpos('XSelf', positions[:7], -1))
    let positions = positions[8:]
  endwhile
endfunction
