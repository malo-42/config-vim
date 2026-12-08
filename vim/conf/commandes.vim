" ==============================================================
"  conf/commandes.vim : commandes uniformes, paramètres, autocmds communs
" ==============================================================

" Les mêmes commandes dans tous les langages. Chaque fichier
" after/ftplugin/<langage>.vim les redéfinit en local au buffer
" (command! -buffer) ; ici, les versions par défaut affichent seulement
" un message pour les types de fichiers qui ne les ont pas.
command! Lint    call maconf#absent('Lint')
command! Format  call maconf#absent('Format')
command! Run     call maconf#absent('Run')
command! Build   call maconf#absent('Build')
command! Test    call maconf#absent('Test')
command! TestPkg call maconf#absent('TestPkg')

nnoremap <silent> <leader>cm :Lint<CR>
nnoremap <silent> <leader>cf :Format<CR>
nnoremap <silent> <leader>cr :Run<CR>
nnoremap <silent> <leader>cb :Build<CR>
nnoremap <silent> <leader>ct :Test<CR>
nnoremap <silent> <leader>cT :TestPkg<CR>

" Paramètres en bleu italique dans tout le corps des fonctions : le moteur
" est dans autoload/maconf.vim, chaque ftplugin fournit son analyseur
" (b:maconf_parametres). SafeState : Vim est au repos après n'importe
" quelle commande ; le cache sur b:changedtick rend l'appel gratuit.
augroup maconf_parametres
  autocmd!
  autocmd BufWinEnter,WinEnter,TextChanged,InsertLeave,FileType,BufWritePost,CursorHold *
        \ call maconf#parametres()
  if exists('##SafeState')
    autocmd SafeState * call maconf#parametres()
  endif
augroup END

" Un buffer vide sans nom (laissé par :tabnew, :new...) disparaît dès
" qu'on le quitte, au lieu d'encombrer la barre des buffers. Dès qu'on y
" tape quelque chose ou qu'on lui donne un nom, il redevient normal.
augroup buffers_vides
  autocmd!
  autocmd BufEnter,BufLeave,TextChanged,TextChangedI * call maconf#buffers#vide()
  autocmd BufFilePost,BufWritePost * if &bufhidden ==# 'wipe' && &buftype ==# ''
        \ | setlocal bufhidden= | endif
augroup END

augroup active_cursorline
  autocmd!
  autocmd WinEnter,BufEnter * if &buftype !=# 'terminal' | setlocal cursorline | endif
  autocmd WinLeave * setlocal nocursorline
augroup END

augroup auto_reload
  autocmd!
  autocmd FocusGained,BufEnter,CursorHold * silent! checktime
  autocmd VimResized * wincmd =
augroup END

augroup remember_position
  autocmd!
  autocmd BufReadPost *
    \ if &filetype !~# 'gitcommit' && line("'\"") > 1 && line("'\"") <= line("$") |
    \   execute "normal! g`\"" |
    \ endif
augroup END
