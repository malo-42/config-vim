" ==============================================================
"  autoload/maconf/couleurs.vim : définir une couleur en couleurs
"  vraies et en approximation 256 couleurs. Utilisé par
"  colors/maconf.vim et par la barre d'état.
" ==============================================================

" Approximation 256 couleurs pour les terminaux sans couleurs vraies
let s:levels = [0, 95, 135, 175, 215, 255]
function! s:Near(v) abort
  let best = 0
  for i in range(1, 5)
    if abs(s:levels[i] - a:v) < abs(s:levels[best] - a:v)
      let best = i
    endif
  endfor
  return best
endfunction

function! maconf#couleurs#cterm(hex) abort
  if a:hex ==# 'NONE'
    return 'NONE'
  endif
  let r = str2nr(a:hex[1:2], 16)
  let g = str2nr(a:hex[3:4], 16)
  let b = str2nr(a:hex[5:6], 16)
  return string(16 + 36 * s:Near(r) + 6 * s:Near(g) + s:Near(b))
endfunction

" maconf#couleurs#hi(groupe, fg [, bg [, style]])
function! maconf#couleurs#hi(group, fg, ...) abort
  let bg = a:0 >= 1 ? a:1 : 'NONE'
  let style = a:0 >= 2 ? a:2 : 'NONE'
  let cstyle = substitute(style, 'undercurl', 'underline', 'g')
  execute 'highlight ' . a:group
        \ . ' guifg=' . a:fg . ' guibg=' . bg . ' gui=' . style
        \ . ' ctermfg=' . maconf#couleurs#cterm(a:fg)
        \ . ' ctermbg=' . maconf#couleurs#cterm(bg)
        \ . ' cterm=' . cstyle
endfunction
