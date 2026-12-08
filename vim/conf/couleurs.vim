" ==============================================================
"  conf/couleurs.vim : palette, puis le colorscheme maconf
"  (vim/colors/maconf.vim), qui l'applique aux groupes de couleurs.
"  Lue aussi par la barre d'état (couleur selon le mode).
" ==============================================================

" bg = 'NONE' pour garder le fond de ton terminal.
let g:maconf_palette = {
      \ 'bg':      '#000000',
      \ 'bg1':     '#11111a',
      \ 'bg2':     '#1b1b29',
      \ 'sel':     '#2b3d73',
      \ 'fg':      '#e4e8f2',
      \ 'fg2':     '#b4bbd0',
      \ 'dim':     '#59607a',
      \ 'faint':   '#2c3046',
      \ 'comment': '#6e7b9a',
      \ 'op':      '#d0d6e4',
      \ 'violet':  '#c792ea',
      \ 'yellow':  '#ffd866',
      \ 'sky':     '#82d4ff',
      \ 'green':   '#5af78e',
      \ 'orange':  '#ffab70',
      \ 'pink':    '#ff7eb6',
      \ 'cyan':    '#56e0e0',
      \ 'red':     '#ff5f7a',
      \ 'blue':    '#6cb6ff',
      \ }

silent! colorscheme maconf
