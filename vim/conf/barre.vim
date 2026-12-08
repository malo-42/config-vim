" ==============================================================
"  conf/barre.vim : barre d'état (couleur selon le mode, branche git)
" ==============================================================

" Fonctions et couleurs par mode : autoload/maconf/barre.vim

" Branche git du fichier, recalculée en entrant dans le buffer, au retour
" du focus et après une commande :! (git switch...)
augroup git_branch
  autocmd!
  autocmd BufEnter,FocusGained,ShellCmdPost * call maconf#barre#maj_branche()
augroup END

set statusline=%!maconf#barre#statut()

if exists('##ModeChanged')
  augroup mode_color
    autocmd!
    autocmd ModeChanged * call maconf#barre#couleur_mode()
  augroup END
endif
