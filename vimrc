" ==============================================================
"  vimrc : point d'entrée (C / Python / Go / Makefile)
"  Vim 8.2 à 9.1 · aucun plugin · rien à installer
"  Ce fichier ne fait que charger les autres, dans cet ordre :
"    Réglages communs     : ~/.vim/conf/<thème>.vim
"    Couleurs             : ~/.vim/colors/maconf.vim
"    Fonctions            : ~/.vim/autoload/maconf.vim et maconf/<thème>.vim
"    Réglages par langage : ~/.vim/after/ftplugin/<langage>.vim
"  <leader> = Espace · Espace+H affiche les raccourcis
" ==============================================================

set nocompatible
set encoding=utf-8
scriptencoding utf-8
" La touche <leader> doit être choisie AVANT le premier mapping qui
" l'utilise (sinon ces mappings restent sur « \ »)
let mapleader = ' '

runtime conf/base.vim         " options générales, souris, undo, terminal
runtime conf/langages.vim     " options lues par les fichiers de syntaxe
runtime conf/couleurs.vim     " palette, puis colorscheme maconf
runtime conf/commandes.vim    " :Lint :Format :Run…, autocmds communs
runtime conf/barre.vim        " barre d'état
runtime conf/mappings.vim     " mappings de base
runtime conf/buffers.vim      " barre du haut, buffers et onglets
runtime conf/fenetres.vim     " fenêtres, terminal, explorateur
runtime conf/recherche.vim    " find (fichiers), grep (texte), quickfix
runtime conf/edition.vim      " commenter, espaces de fin, copier-coller
runtime conf/revue.vim        " revue de code avec git
runtime conf/signes.vim       " signes git dans la marge
runtime conf/bascules.vim     " bascules Espace+u…, aide

" Réglages locaux (propres à la machine, hors dépôt), chargés en dernier
if filereadable(expand('~/.vimrc.local'))
  source ~/.vimrc.local
endif
