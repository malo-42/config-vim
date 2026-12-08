" ==============================================================
"  conf/buffers.vim : barre du haut, buffers et onglets
" ==============================================================

" Fonctions : autoload/maconf/buffers.vim

" Barre du haut : les buffers à gauche, les onglets à droite (s'il y en a
" plusieurs). Les buffers défilent pour toujours montrer le buffer courant.
set showtabline=2
set tabline=%!maconf#buffers#tabline()

" Clic dans la barre du haut :
"   clic gauche sur un buffer   -> ce buffer s'affiche
"   clic milieu sur un buffer   -> ce buffer se ferme (s'il est enregistré)
"   clic sur un numéro d'onglet -> cet onglet (géré par Vim, via %NT)
" Ailleurs, la souris garde son comportement normal (sélection, etc.).
"
" <Cmd> existe depuis Vim 8.2.1978 : avant, le clic reste celui de Vim
if has('patch-8.2.1978')
  for s:m in ['n', 'x', 'i']
    execute s:m . 'noremap <expr> <silent> <LeftMouse> maconf#buffers#clic_gauche()'
    execute s:m . 'noremap <expr> <silent> <MiddleMouse> maconf#buffers#clic_milieu()'
  endfor
  unlet s:m
endif

" Buffers
nnoremap <silent> L :bnext<CR>
nnoremap <silent> H :bprevious<CR>
nnoremap <silent> ]b :bnext<CR>
nnoremap <silent> [b :bprevious<CR>

for i in range(1, 9)
  execute 'nnoremap <silent> <leader>' . i . ' :call maconf#buffers#aller_numero(' . i . ')<CR>'
endfor

nnoremap <silent> <leader><leader> :silent! buffer #<CR>
nnoremap <leader>b :buffer<Space>
nnoremap <leader>B :ls<CR>:buffer<Space>

nnoremap <silent> <leader>x :call maconf#buffers#fermer_courant()<CR>
nnoremap <silent> <leader>X :call maconf#buffers#fermer_autres()<CR>

" Onglets : Tab / Shift+Tab pour passer de l'un à l'autre, Espace+a…
" pour le reste (« a » comme « autre onglet »). Dans un terminal, Tab et
" Ctrl+I sont la même touche : le saut avant de la jumplist (Ctrl+I) passe
" donc sur Ctrl+N ; Ctrl+O reste le saut arrière.
nnoremap <silent> <Tab>   :tabnext<CR>
nnoremap <silent> <S-Tab> :tabprevious<CR>
nnoremap <C-n> <C-i>
nnoremap <silent> <leader>an :tabnew<CR>
nnoremap <silent> <leader>ac :tabclose<CR>
nnoremap <silent> <leader>ao :tabonly<CR>
nnoremap <silent> <leader>ab :tab split<CR>
nnoremap <silent> <leader>ah :silent! -tabmove<CR>
nnoremap <silent> <leader>al :silent! +tabmove<CR>
for i in range(1, 9)
  execute 'nnoremap <silent> <leader>a' . i . ' :silent! tabnext ' . i . '<CR>'
endfor
