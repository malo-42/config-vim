" ==============================================================
"  autoload/maconf/edition.vim : réindenter, commenter, espaces de
"  fin, copier-coller avec le presse-papiers du système.
"  Réglages et raccourcis : conf/edition.vim, conf/mappings.vim
" ==============================================================

" Réindente tout le fichier sans bouger la vue
function! maconf#edition#reindenter() abort
  let view = winsaveview()
  keepjumps normal! gg=G
  call winrestview(view)
endfunction

" Commente les lignes, ou les décommente si toutes le sont déjà
function! maconf#edition#commenter() range abort
  let parts = split(&commentstring, '%s', 1)
  if len(parts) < 2
    echo 'Pas de commentstring pour ce type de fichier'
    return
  endif
  let l = trim(parts[0])
  let r = trim(parts[1])
  let lnums = range(a:firstline, a:lastline)
  let pat = '^\s*\V' . escape(l, '\')
  let all = 1
  for n in lnums
    let t = getline(n)
    if t =~# '\S' && t !~# pat
      let all = 0
      break
    endif
  endfor
  for n in lnums
    let t = getline(n)
    if t !~# '\S'
      continue
    endif
    if all
      let t = substitute(t, '^\(\s*\)\V' . escape(l, '\') . '\m \=', '\1', '')
      if !empty(r)
        let t = substitute(t, '\m \=\V' . escape(r, '\') . '\m\s*$', '', '')
      endif
    else
      let ind = matchstr(t, '^\s*')
      let t = ind . l . ' ' . strpart(t, len(ind)) . (empty(r) ? '' : ' ' . r)
    endif
    call setline(n, t)
  endfor
endfunction

function! maconf#edition#espaces_fin() abort
  let view = winsaveview()
  keeppatterns silent %substitute/\s\+$//e
  call winrestview(view)
endfunction

" --- Presse-papiers ---
" Commandes externes [copier, coller] selon le système ('' si absente)
function! s:OutilsPressePapiers() abort
  if exists('s:outils_pp')
    return s:outils_pp
  endif
  let s:outils_pp = ['', '']
  if !empty($WAYLAND_DISPLAY) && executable('wl-copy')
    let s:outils_pp = ['wl-copy', executable('wl-paste') ? 'wl-paste --no-newline' : '']
  elseif !empty($DISPLAY) && executable('xclip')
    let s:outils_pp = ['xclip -selection clipboard -in', 'xclip -selection clipboard -out']
  elseif !empty($DISPLAY) && executable('xsel')
    let s:outils_pp = ['xsel --clipboard --input', 'xsel --clipboard --output']
  elseif executable('pbcopy')
    let s:outils_pp = ['pbcopy', executable('pbpaste') ? 'pbpaste' : '']
  elseif executable('clip.exe')
    let s:outils_pp = ['clip.exe', '']
  endif
  return s:outils_pp
endfunction

" OSC 52 : le terminal place lui-même le texte dans le presse-papiers
function! s:Osc52(texte) abort
  if has('gui_running') || !exists('*echoraw') || strlen(a:texte) > 74994
    return 0
  endif
  if exists('*base64_encode') && exists('*str2blob')
    let b64 = base64_encode(str2blob([a:texte]))
  elseif executable('base64')
    let b64 = substitute(system('base64', a:texte), '\n', '', 'g')
  else
    return 0
  endif
  let seq = "\e]52;c;" . b64 . "\x07"
  if !empty($TMUX)
    let seq = "\ePtmux;\e" . seq . "\e\\"
  endif
  call echoraw(seq)
  return 1
endfunction

" Après une copie dans le registre " : l'envoie au presse-papiers système
function! maconf#edition#copier() abort
  let texte = getreg('"')
  let nb = len(split(texte, "\n", 1)) - (texte =~# "\n$" ? 1 : 0)
  let ou = 'dans Vim seulement'
  if has('clipboard')
    call setreg('+', texte, getregtype('"'))
    let ou = 'presse-papiers'
  else
    let cmd = s:OutilsPressePapiers()[0]
    if !empty(cmd)
      call system(cmd, texte)
      if !v:shell_error
        let ou = 'presse-papiers'
      endif
    endif
    if ou !=# 'presse-papiers' && s:Osc52(texte)
      let ou = 'presse-papiers (OSC 52)'
    endif
  endif
  echo 'Copié : ' . nb . ' ligne(s), ' . ou
endfunction

" Avant de coller : nom du registre qui contient le presse-papiers
" système (il est d'abord recopié dans " s'il vient d'un outil externe)
function! maconf#edition#registre_coller() abort
  if has('clipboard')
    return '+'
  endif
  let cmd = s:OutilsPressePapiers()[1]
  if !empty(cmd)
    let texte = system(cmd)
    if !v:shell_error && !empty(texte) && texte !=# getreg('"')
      call setreg('"', texte, texte =~# "\n$" ? 'V' : 'v')
    endif
  endif
  return '"'
endfunction
