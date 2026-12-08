" ==============================================================
"  conf/revue.vim : revue de code : fichiers modifiés, diff contre git
" ==============================================================

" Fonctions : autoload/maconf/revue.vim

" :OpenAll [motifs]   ouvre tous les fichiers du dépôt (ou des motifs)
" :OpenChanged [ref]  ouvre les fichiers modifiés depuis HEAD (ou ref)
" :DiffBase [ref]     diff du fichier avec HEAD (ou ref), :DiffEnd pour finir
command! -nargs=* -complete=file OpenAll call maconf#revue#ouvrir_tout(<f-args>)
command! -nargs=? -complete=custom,maconf#revue#refs OpenChanged call maconf#revue#ouvrir_modifies(<q-args>)
command! -nargs=? -complete=custom,maconf#revue#refs DiffBase call maconf#revue#diff_base(<q-args>)
command! DiffEnd call maconf#revue#diff_fin()

nnoremap <silent> <leader>oa :OpenAll<CR>
nnoremap <silent> <leader>oc :OpenChanged<CR>
nnoremap <leader>ob :OpenChanged<Space>
nnoremap <silent> <leader>od :DiffBase<CR>
nnoremap <leader>oD :DiffBase<Space>
nnoremap <silent> <leader>oq :DiffEnd<CR>

" Copier le chemin du fichier (yp) ou chemin:ligne (yl)
nnoremap <silent> <leader>yp :call maconf#revue#copier_chemin(0)<CR>
nnoremap <silent> <leader>yl :call maconf#revue#copier_chemin(1)<CR>
