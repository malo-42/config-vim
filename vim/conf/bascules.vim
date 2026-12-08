" ==============================================================
"  conf/bascules.vim : bascules (Espace + u + lettre) et aide
" ==============================================================

nnoremap <silent> <leader>un :setlocal relativenumber!<CR>
nnoremap <silent> <leader>uw :setlocal wrap!<CR>
nnoremap <silent> <leader>us :setlocal spell!<CR>
nnoremap <silent> <leader>ul :setlocal list!<CR>
nnoremap <silent> <leader>ug :call maconf#signes#basculer()<CR>

" :SynGroup (Espace+?) : groupes de syntaxe sous le curseur
command! SynGroup call maconf#aide#syntaxe()
nnoremap <silent> <leader>? :SynGroup<CR>

" :Aide (ou Espace+H) : les raccourcis principaux dans une bulle. Le
" texte est dans autoload/maconf/aide.vim
command! Aide call maconf#aide#afficher()
nnoremap <silent> <leader>H :Aide<CR>
