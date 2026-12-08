" ==============================================================
"  autoload/maconf/buffers.vim : barre du haut (buffers à gauche,
"  onglets à droite), clics, aller à un buffer, fermer un buffer.
"  Réglages et raccourcis : conf/buffers.vim
" ==============================================================

" Un buffer vide sans nom (laissé par :tabnew, :new...) disparaît dès
" qu'on le quitte, au lieu d'encombrer la barre des buffers. Dès qu'on y
" tape quelque chose ou qu'on lui donne un nom, il redevient normal.
function! maconf#buffers#vide() abort
  if &buftype !=# '' || !empty(bufname('%'))
    return
  endif
  let vide = !&modified && line('$') == 1 && getline(1) ==# ''
  let &l:bufhidden = vide ? 'wipe' : ''
endfunction

" Zones cliquables des buffers dans la barre du haut : [début, fin, bufnr]
" (colonnes d'écran, à partir de 1), recalculées à chaque affichage
let s:zones_buffers = []

function! s:BufferLabel(buf, tails) abort
  if empty(a:buf.name)
    return '[Sans nom]'
  endif
  let tail = fnamemodify(a:buf.name, ':t')
  if count(a:tails, tail) > 1
    return fnamemodify(a:buf.name, ':~:.')
  endif
  return tail
endfunction

function! s:VisibleRange(widths, current, largeur) abort
  let first = a:current
  let last = a:current
  let used = a:widths[a:current]
  let grew = 1
  while grew
    let grew = 0
    if last + 1 < len(a:widths) && used + a:widths[last + 1] <= a:largeur
      let last += 1
      let used += a:widths[last]
      let grew = 1
    endif
    if first > 0 && used + a:widths[first - 1] <= a:largeur
      let first -= 1
      let used += a:widths[first]
      let grew = 1
    endif
  endwhile
  return [first, last]
endfunction

function! maconf#buffers#tabline() abort
  " onglets à droite : « 1 2 3 », l'onglet courant en violet. %NT rend
  " chaque numéro cliquable (Vim gère ce clic lui-même).
  let onglets = ''
  let largeur_onglets = 0
  if tabpagenr('$') > 1
    for t in range(1, tabpagenr('$'))
      let label = ' ' . t . ' '
      let onglets .= (t == tabpagenr() ? '%#TabPageSel#' : '%#TabPage#')
            \ . '%' . t . 'T' . label
      let largeur_onglets += strwidth(label)
    endfor
    let onglets = '%#TabLineFill#%=%#TabLineFill# onglets ' . onglets . '%T'
    let largeur_onglets += 9
  endif

  let s:zones_buffers = []
  let buffers = getbufinfo({'buflisted': 1})
  if empty(buffers)
    return '%#TabLineFill#' . onglets
  endif
  let tails = map(copy(buffers), 'fnamemodify(v:val.name, ":t")')
  let labels = []
  for i in range(len(buffers))
    call add(labels, ' ' . (i + 1) . ':' . s:BufferLabel(buffers[i], tails)
          \ . (buffers[i].changed ? ' +' : '') . ' ')
  endfor
  let current = max([0, index(map(copy(buffers), 'v:val.bufnr'), bufnr('%'))])
  let largeur = max([10, &columns - largeur_onglets - 1])
  " un nom trop long pour la barre est coupé par la gauche : « <…fin »
  if strwidth(labels[current]) > largeur
    let labels[current] = ' <' . strcharpart(labels[current],
          \ strchars(labels[current]) - largeur + 2)
  endif
  let [first, last] = s:VisibleRange(map(copy(labels), 'strwidth(v:val)'),
        \ current, largeur)
  let line = ''
  let col = 1
  for i in range(first, last)
    let w = strwidth(labels[i])
    call add(s:zones_buffers, [col, col + w - 1, buffers[i].bufnr])
    let col += w
    let line .= buffers[i].bufnr == bufnr('%') ? '%#TabLineSel#' : '%#TabLine#'
    let line .= substitute(labels[i], '%', '%%', 'g')
  endfor
  return line . '%#TabLineFill#' . onglets
endfunction

" Buffer sous la souris dans la barre du haut, sinon 0
function! s:BufferSousSouris() abort
  let visible = &showtabline == 2 || (&showtabline == 1 && tabpagenr('$') > 1)
  if !exists('*getmousepos') || !visible
    return 0
  endif
  " la barre du haut occupe toujours la ligne 1 de l'écran
  let pos = getmousepos()
  if pos.screenrow != 1
    return 0
  endif
  for [debut, fin, buf] in s:zones_buffers
    if pos.screencol >= debut && pos.screencol <= fin
      return buf
    endif
  endfor
  return 0
endfunction

function! maconf#buffers#aller(buf) abort
  " depuis un terminal ou la quickfix, on revient d'abord à une fenêtre normale
  if &buftype !=# ''
    for w in range(1, winnr('$'))
      if getbufvar(winbufnr(w), '&buftype') ==# ''
        execute w . 'wincmd w'
        break
      endif
    endfor
  endif
  execute 'buffer ' . a:buf
endfunction

function! maconf#buffers#fermer(buf) abort
  if getbufvar(a:buf, '&modified')
    call maconf#avertir('« ' . fnamemodify(bufname(a:buf), ':t')
          \ . ' » est modifié : enregistre-le avant de le fermer')
  elseif a:buf == bufnr('%')
    call maconf#buffers#fermer_courant()
  else
    execute 'bdelete ' . a:buf
  endif
  redrawtabline
endfunction

function! maconf#buffers#clic_gauche() abort
  let buf = s:BufferSousSouris()
  return buf ? "\<Cmd>call maconf#buffers#aller(" . buf . ")\<CR>" : "\<LeftMouse>"
endfunction

function! maconf#buffers#clic_milieu() abort
  let buf = s:BufferSousSouris()
  return buf ? "\<Cmd>call maconf#buffers#fermer(" . buf . ")\<CR>" : "\<MiddleMouse>"
endfunction

function! maconf#buffers#aller_numero(n) abort
  let buffers = getbufinfo({'buflisted': 1})
  if a:n <= len(buffers)
    execute 'buffer' buffers[a:n - 1].bufnr
  endif
endfunction

function! maconf#buffers#fermer_courant() abort
  let cur = bufnr('%')
  if &modified
    echohl ErrorMsg
    echo 'Buffer modifié : sauvegarde (Espace+w) ou :bd!'
    echohl None
    return
  endif
  if !buflisted(cur)
    bdelete
    return
  endif
  if len(getbufinfo({'buflisted': 1})) > 1
    let alt = bufnr('#')
    if alt > 0 && alt != cur && buflisted(alt)
      buffer #
    else
      bprevious
    endif
  else
    enew
  endif
  if buflisted(cur)
    execute 'bdelete' cur
  endif
endfunction

function! maconf#buffers#fermer_autres() abort
  let cur = bufnr('%')
  let skipped = 0
  for info in getbufinfo({'buflisted': 1})
    if info.bufnr == cur
      continue
    endif
    if info.changed
      let skipped += 1
    else
      execute 'bdelete' info.bufnr
    endif
  endfor
  if skipped
    echohl WarningMsg
    echo skipped . ' buffer(s) modifié(s) conservé(s)'
    echohl None
  endif
endfunction
