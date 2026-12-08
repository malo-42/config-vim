" ==============================================================
"  autoload/maconf/fenetres.vim : zoom d'une fenêtre.
"  Réglages et raccourcis : conf/fenetres.vim
" ==============================================================

" Zoom : agrandit la fenêtre courante, puis restaure la disposition
function! maconf#fenetres#zoom() abort
  if exists('t:zoom_restore')
    execute t:zoom_restore
    unlet t:zoom_restore
  elseif winnr('$') > 1
    let t:zoom_restore = winrestcmd()
    resize
    vertical resize
  endif
endfunction
