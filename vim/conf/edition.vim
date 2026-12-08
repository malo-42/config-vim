" ==============================================================
"  conf/edition.vim : commenter, espaces de fin, souris et copier-coller
" ==============================================================

" Fonctions : autoload/maconf/edition.vim

" Commenter / décommenter la ligne ou la sélection (selon commentstring)
nnoremap <silent> <leader>/ :call maconf#edition#commenter()<CR>
xnoremap <silent> <leader>/ :call maconf#edition#commenter()<CR>
nnoremap <silent> gcc :call maconf#edition#commenter()<CR>
xnoremap <silent> gc :call maconf#edition#commenter()<CR>

" Supprimer les espaces en fin de ligne
command! Trim call maconf#edition#espaces_fin()
nnoremap <silent> <leader>cw :call maconf#edition#espaces_fin()<CR>

" --- Souris et presse-papiers ---
" Sélectionner à la souris (glisser, double-clic = un mot, triple-clic =
" une ligne), puis :
"   Ctrl+C  copier la sélection        (aussi Espace+y)
"   Ctrl+X  couper la sélection
"   Ctrl+V  coller, en mode normal, insertion, visuel ou commande
"           (aussi Espace+p)
" Le texte va dans le presse-papiers du système quand c'est possible :
" registre + si Vim a +clipboard, sinon wl-copy, xclip, xsel, pbcopy ou
" clip.exe, sinon la séquence OSC 52 (comprise par la plupart des
" terminaux récents). Il reste dans tous les cas dans le registre de Vim,
" donc Ctrl+V recolle toujours ce qui vient d'être copié.
" Ctrl+V servait au mode visuel bloc : il passe sur Ctrl+Q (déjà prévu
" par Vim pour ça), qui sert aussi à insérer un caractère spécial.
" Pour la sélection du terminal lui-même (sans Vim) : Shift + glisser.

xnoremap <silent> <C-c> y:<C-u>call maconf#edition#copier()<CR>
xnoremap <silent> <leader>y y:<C-u>call maconf#edition#copier()<CR>
xnoremap <silent> <C-x> d:<C-u>call maconf#edition#copier()<CR>
nnoremap <expr> <silent> <C-v> '"' . maconf#edition#registre_coller() . 'P'
nnoremap <expr> <silent> <leader>p '"' . maconf#edition#registre_coller() . 'P'
" en visuel, le texte collé remplace la sélection sans écraser le registre
xnoremap <expr> <silent> <C-v> '"' . maconf#edition#registre_coller() . (has('patch-8.2.4242') ? 'P' : 'p')
xnoremap <expr> <silent> <leader>p '"' . maconf#edition#registre_coller() . (has('patch-8.2.4242') ? 'P' : 'p')
" en insertion, <C-g>u permet d'annuler le collage seul ; <C-r><C-o>
" colle le texte tel quel, sans réindentation
inoremap <expr> <C-v> "\<C-g>u\<C-r>\<C-o>" . maconf#edition#registre_coller()
cnoremap <expr> <C-v> "\<C-r>\<C-r>" . maconf#edition#registre_coller()
nnoremap <C-q> <C-v>
xnoremap <C-q> <C-v>
