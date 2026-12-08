" ==============================================================
"  autoload/maconf/signes.vim : signes dans la marge. Git : lignes
"  ajoutées, modifiées, supprimées par rapport au dernier commit.
"  Lint : lignes signalées par :Lint, :Build, :Norm.
"  Réglages et raccourcis : conf/signes.vim
" ==============================================================

let s:groupe = 'maconf_git'

function! s:Definir() abort
  if exists('s:definis')
    return
  endif
  call sign_define('MaconfGitAjout', {'text': '▎', 'texthl': 'SignAjout'})
  call sign_define('MaconfGitModif', {'text': '▎', 'texthl': 'SignModif'})
  call sign_define('MaconfGitSuppr', {'text': '▁', 'texthl': 'SignSuppr'})
  call sign_define('MaconfGitSupprHaut', {'text': '▔', 'texthl': 'SignSuppr'})
  call sign_define('MaconfLint', {'text': '●', 'texthl': 'SignSuppr'})
  let s:definis = 1
endfunction

" --------------------------------------------------------------
" 1. Calcul (sans git : testable seul)
" --------------------------------------------------------------
" Blocs de différences entre deux listes de lignes, au format de
" « @@ -a,b +c,d @@ » : [a, b, c, d]. Quand d vaut 0 (lignes
" supprimées), c est la ligne après laquelle elles étaient (0 = au début).
function! maconf#signes#hunks(ancien, nouveau) abort
  if exists('*diff')
    let res = []
    for h in diff(a:ancien, a:nouveau, {'output': 'indices'})
      call add(res, [h.from_idx + (h.from_count ? 1 : 0), h.from_count,
            \ h.to_idx + (h.to_count ? 1 : 0), h.to_count])
    endfor
    return res
  endif
  return s:HunksExterne(a:ancien, a:nouveau)
endfunction

" Vim sans diff() (avant 9.1.0071) : la commande diff du système
function! s:HunksExterne(ancien, nouveau) abort
  if !executable('diff')
    return []
  endif
  let [fa, fb] = [tempname(), tempname()]
  call writefile(a:ancien, fa)
  call writefile(a:nouveau, fb)
  let sortie = systemlist('diff -U0 ' . shellescape(fa) . ' ' . shellescape(fb))
  call delete(fa)
  call delete(fb)
  let res = []
  for l in sortie
    let m = matchlist(l, '^@@ -\(\d\+\)\%(,\(\d\+\)\)\= +\(\d\+\)\%(,\(\d\+\)\)\= @@')
    if !empty(m)
      call add(res, [str2nr(m[1]), m[2] ==# '' ? 1 : str2nr(m[2]),
            \ str2nr(m[3]), m[4] ==# '' ? 1 : str2nr(m[4])])
    endif
  endfor
  return res
endfunction

" Blocs -> [[ligne, type]], type : Ajout, Modif, Suppr (lignes
" supprimées juste en dessous) ou SupprHaut (au début du fichier)
function! maconf#signes#depuis_hunks(hunks) abort
  let signes = {}
  for [a, b, c, d] in a:hunks
    if b == 0
      for l in range(c, c + d - 1)
        let signes[l] = 'Ajout'
      endfor
    elseif d == 0
      let [l, type] = c == 0 ? [1, 'SupprHaut'] : [c, 'Suppr']
      if !has_key(signes, l)
        let signes[l] = type
      endif
    else
      for l in range(c, c + d - 1)
        let signes[l] = l - c < b ? 'Modif' : 'Ajout'
      endfor
    endif
  endfor
  return map(sort(keys(signes), 'N'), '[str2nr(v:val), signes[v:val]]')
endfunction

" Blocs -> [ajoutées, modifiées, supprimées] (lignes), pour la barre d'état
function! maconf#signes#resume(hunks) abort
  let [a, m, s] = [0, 0, 0]
  for [_, b, _, d] in a:hunks
    let m += min([b, d])
    let a += max([d - b, 0])
    let s += max([b - d, 0])
  endfor
  return [a, m, s]
endfunction

" --------------------------------------------------------------
" 2. Version du dernier commit et placement des signes
" --------------------------------------------------------------
" Lignes du fichier dans HEAD, ou v:null (hors dépôt, fichier non suivi,
" fichier trop gros, git absent)
function! s:Base(buf) abort
  let f = fnamemodify(bufname(a:buf), ':p')
  if !executable('git') || !filereadable(f) || getfsize(f) > 1000000
    return v:null
  endif
  let lignes = systemlist('git -C ' . shellescape(fnamemodify(f, ':h'))
        \ . ' show ' . shellescape('HEAD:./' . fnamemodify(f, ':t')) . ' 2>/dev/null')
  return v:shell_error ? v:null : lignes
endfunction

" Recalcule les signes du buffer ; rafraichir : relire la version de HEAD
" (à l'ouverture, à l'enregistrement, après une commande externe)
function! maconf#signes#maj(buf, rafraichir) abort
  if !bufexists(a:buf)
    return
  endif
  call s:Definir()
  call sign_unplace(s:groupe, {'buffer': a:buf})
  call setbufvar(a:buf, 'maconf_git_debuts', [])
  call setbufvar(a:buf, 'maconf_git_resume', [])
  if !get(g:, 'maconf_signes_git', 1) || getbufvar(a:buf, '&buftype') !=# ''
    return
  endif
  if a:rafraichir || type(getbufvar(a:buf, 'maconf_git_base', 0)) == v:t_number
    call setbufvar(a:buf, 'maconf_git_base', s:Base(a:buf))
  endif
  let base = getbufvar(a:buf, 'maconf_git_base')
  if type(base) != v:t_list
    return
  endif
  let hunks = maconf#signes#hunks(base, getbufline(a:buf, 1, '$'))
  call sign_placelist(map(maconf#signes#depuis_hunks(hunks), {_, s ->
        \ {'buffer': a:buf, 'group': s:groupe, 'lnum': s[0],
        \  'name': 'MaconfGit' . s[1], 'priority': 5}}))
  call setbufvar(a:buf, 'maconf_git_resume', maconf#signes#resume(hunks))
  call setbufvar(a:buf, 'maconf_git_debuts',
        \ uniq(map(hunks, 'max([1, v:val[2]])')))
endfunction

" ]h / [h : changement suivant / précédent
function! maconf#signes#suivant(sens) abort
  let debuts = get(b:, 'maconf_git_debuts', [])
  let l = line('.')
  let cibles = a:sens > 0 ? filter(copy(debuts), 'v:val > l')
        \ : reverse(filter(copy(debuts), 'v:val < l'))
  if empty(cibles)
    call maconf#avertir(empty(debuts) ? 'Aucun changement depuis le dernier commit'
          \ : 'Pas d''autre changement ' . (a:sens > 0 ? 'plus bas' : 'plus haut'))
    return
  endif
  normal! m'
  call cursor(cibles[0], 1)
endfunction

" Espace+ug : afficher / cacher les signes dans tous les buffers
function! maconf#signes#basculer() abort
  let g:maconf_signes_git = !get(g:, 'maconf_signes_git', 1)
  for info in getbufinfo({'bufloaded': 1})
    call maconf#signes#maj(info.bufnr, 0)
  endfor
  echo 'Signes git : ' . (g:maconf_signes_git ? 'affichés' : 'cachés')
endfunction

" --------------------------------------------------------------
" 3. Lint : les lignes signalées par :Lint, :Build, :Norm
" --------------------------------------------------------------
" Par numéro de signe (le signe suit sa ligne quand on édite) : le
" message, et le texte de la ligne au moment du lint
let s:messages_lint = get(s:, 'messages_lint', {})
let s:textes_lint = get(s:, 'textes_lint', {})

" Remplace tous les signes de lint par ceux des entrées de la quickfix
function! maconf#signes#lint(items) abort
  call s:Definir()
  call sign_unplace('maconf_lint')
  let s:messages_lint = {}
  let s:textes_lint = {}
  let par_ligne = {}
  for it in a:items
    let buf = get(it, 'bufnr', 0)
    if buf <= 0 && !empty(get(it, 'filename', ''))
      let buf = bufnr(fnamemodify(it.filename, ':p'))
    endif
    if !get(it, 'valid', 0) || buf <= 0 || !bufloaded(buf) || get(it, 'lnum', 0) <= 0
      continue
    endif
    let cle = buf . ':' . it.lnum
    let par_ligne[cle] = get(par_ligne, cle, []) + [substitute(it.text, '^\s\+', '', '')]
  endfor
  for [cle, textes] in items(par_ligne)
    let [buf, lnum] = map(split(cle, ':'), 'str2nr(v:val)')
    let id = sign_place(0, 'maconf_lint', 'MaconfLint', buf, {'lnum': lnum, 'priority': 8})
    let s:messages_lint[id] = join(textes, ' · ')
    let s:textes_lint[id] = get(getbufline(buf, lnum), 0, '')
  endfor
endfunction

" Signe de lint sur la ligne du curseur : [id] ou []
function! s:LintIci() abort
  let ici = sign_getplaced('%', {'group': 'maconf_lint', 'lnum': line('.')})
  return empty(ici) || empty(ici[0].signs) ? [] : [ici[0].signs[0].id]
endfunction

" Texte modifié : une ligne signalée dont le texte a changé ne l'est plus
function! maconf#signes#lint_modifie() abort
  let places = sign_getplaced('%', {'group': 'maconf_lint'})
  for s in empty(places) ? [] : places[0].signs
    if getline(s.lnum) !=# get(s:textes_lint, s.id, '')
      call sign_unplace('maconf_lint', {'id': s.id})
      silent! call remove(s:messages_lint, s.id)
      silent! call remove(s:textes_lint, s.id)
    endif
  endfor
endfunction

" Curseur arrêté sur une ligne signalée : son message en bas de l'écran
" (coupé à la largeur), effacé en la quittant
function! maconf#signes#lint_message() abort
  let ici = s:LintIci()
  let texte = empty(ici) ? '' : get(s:messages_lint, ici[0], '')
  if texte ==# get(s:, 'affiche', '')
    return
  endif
  let s:affiche = texte
  echo strcharpart(texte, 0, &columns - 12)
endfunction
