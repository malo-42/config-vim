" ==============================================================
"  conf/fenetres.vim : fenêtres, terminal, explorateur
" ==============================================================

nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nnoremap <silent> <C-Up>    :resize +2<CR>
nnoremap <silent> <C-Down>  :resize -2<CR>
nnoremap <silent> <C-Left>  :vertical resize -2<CR>
nnoremap <silent> <C-Right> :vertical resize +2<CR>
nnoremap <silent> <leader>- :split<CR>
nnoremap <silent> <leader><Bar> :vsplit<CR>
nnoremap <silent> <leader>= <C-w>=

" Zoom : agrandit la fenêtre courante, puis restaure la disposition
nnoremap <silent> <leader>z :call maconf#fenetres#zoom()<CR>

" Terminal (fonctions dans autoload/maconf.vim, zoom dans
" autoload/maconf/fenetres.vim)
"   Espace+t  ouvre / ferme toujours le même terminal en bas
"   Espace+T  nouveau terminal en split vertical
"   Espace+at nouveau terminal dans un onglet
nnoremap <silent> <leader>t :call maconf#basculer_terminal()<CR>
nnoremap <silent> <leader>T :call maconf#terminal('vertical', maconf#dossier())<CR>
nnoremap <silent> <leader>at :call maconf#terminal('onglet', maconf#dossier())<CR>
tnoremap <Esc><Esc> <C-w>N
tnoremap <C-h> <C-w>h
tnoremap <C-j> <C-w>j
tnoremap <C-k> <C-w>k
tnoremap <C-l> <C-w>l

" netrw prend Ctrl+H et Ctrl+L pour lui : on les rend aux fenêtres
augroup netrw_maps
  autocmd!
  autocmd FileType netrw nnoremap <buffer> <silent> <C-h> <C-w>h
  autocmd FileType netrw nnoremap <buffer> <silent> <C-l> <C-w>l
augroup END

nnoremap <silent> <leader>e :Lexplore<CR>
nnoremap <silent> - :Explore<CR>
let g:netrw_liststyle = 3
let g:netrw_banner = 0
let g:netrw_winsize = 25
let g:netrw_browse_split = 4
let g:netrw_list_hide = '\.o$,\.pyc$,__pycache__'
