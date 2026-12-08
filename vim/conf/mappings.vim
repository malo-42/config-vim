" ==============================================================
"  conf/mappings.vim : mappings de base
" ==============================================================

nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>
nnoremap <silent> <leader>h :nohlsearch<CR>
nnoremap Q <nop>
nnoremap Y y$

nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz
nnoremap n nzzzv
nnoremap N Nzzzv
nnoremap * *zzzv
nnoremap # #zzzv

vnoremap < <gv
vnoremap > >gv

vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv

xnoremap * "zy/\V<C-r>=escape(@z, '/\')<CR><CR>

" Remplacer le mot sous le curseur (ou la sélection), avec confirmation
nnoremap <leader>s :%s/\<<C-r><C-w>\>//gc<Left><Left><Left>
xnoremap <leader>s "zy:%s/\V<C-r>=escape(@z, '/\')<CR>//gc<Left><Left><Left>

command! -bang W  write<bang>
command! -bang Q  quit<bang>
command! -bang Wq wq<bang>
command! -bang WQ wq<bang>
command! Sudow execute 'write !sudo tee % >/dev/null' | edit!

" Réindenter tout le fichier sans bouger la vue
nnoremap <silent> <leader>i :call maconf#edition#reindenter()<CR>
