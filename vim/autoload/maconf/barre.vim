" ==============================================================
"  autoload/maconf/barre.vim : fonctions de la barre d'état. Réglages :
"  conf/barre.vim. Couleurs : palette de conf/couleurs.vim.
" ==============================================================

let s:modes = {
      \ 'n': 'NORMAL', 'i': 'INSERT', 'R': 'REPLACE', 'v': 'VISUAL',
      \ 'V': 'V-LINE', "\<C-v>": 'V-BLOCK', 'c': 'COMMAND', 't': 'TERMINAL',
      \ 's': 'SELECT', 'S': 'S-LINE',
      \ }
let s:p = g:maconf_palette
let s:mode_colors = {
      \ 'n': s:p.violet, 'i': s:p.green, 'R': s:p.red, 'v': s:p.orange,
      \ 'V': s:p.orange, "\<C-v>": s:p.orange, 'c': s:p.yellow,
      \ 't': s:p.cyan, 's': s:p.pink, 'S': s:p.pink,
      \ }
unlet s:p

function! maconf#barre#mode() abort
  return get(s:modes, mode()[0], toupper(mode()))
endfunction

function! maconf#barre#alerte() abort
  if &buftype !=# ''
    return ''
  endif
  if get(b:, 'stl_tick', -1) != b:changedtick
    let b:stl_tick = b:changedtick
    let b:stl_warn = search('\s\+$', 'nw') ? ' ␣ fin de ligne ' : ''
  endif
  return b:stl_warn
endfunction

" Branche git du fichier, recalculée en entrant dans le buffer, au retour
" du focus et après une commande :! (git switch...)
function! maconf#barre#maj_branche() abort
  if &buftype !=# '' || !executable('git')
    let b:git_branch = ''
    return
  endif
  let dir = expand('%:p:h')
  let out = isdirectory(dir)
        \ ? systemlist('git -C ' . shellescape(dir) . ' branch --show-current 2>/dev/null')
        \ : []
  let b:git_branch = v:shell_error || empty(out) ? '' : out[0]
endfunction

function! maconf#barre#branche() abort
  let b = get(b:, 'git_branch', '')
  return empty(b) ? '' : ' ⎇ ' . b . ' '
endfunction

" Changements depuis le dernier commit : « +3 ~1 -2 » en vert, jaune,
" rouge ; un chiffre à zéro n'est pas affiché (calculés par les signes)
function! s:Resume() abort
  let r = get(b:, 'maconf_git_resume', [])
  let [a, m, s] = len(r) == 3 ? r : [0, 0, 0]
  let morceaux = []
  for [n, signe, groupe] in [[a, '+', 'StlAjout'], [m, '~', 'StlModif'], [s, '-', 'StlSuppr']]
    if n
      call add(morceaux, '%#' . groupe . '#' . signe . n)
    endif
  endfor
  return empty(morceaux) ? '' : join(morceaux, ' ') . ' '
endfunction

function! maconf#barre#statut() abort
  if g:statusline_winid != win_getid()
    return ' %f %m%=%l:%c '
  endif
  let left = '%#StlMode# %{maconf#barre#mode()} %#StlBranch#%{maconf#barre#branche()}'
        \ . s:Resume() . '%#StatusLine# %f %m%r%h%w'
  let right = '%=%{&filetype} │ %{&fileencoding !=# "" ? &fileencoding : &encoding}'
        \ . ' │ %{&fileformat} %#StlWarn#%{maconf#barre#alerte()}%#StlPos# %l:%c  %p%% '
  return left . right
endfunction

function! maconf#barre#couleur_mode() abort
  let m = get(v:event, 'new_mode', mode())[0]
  let col = get(s:mode_colors, m, g:maconf_palette.violet)
  execute 'highlight StlMode guibg=' . col . ' ctermbg=' . maconf#couleurs#cterm(col)
  redrawstatus
endfunction
