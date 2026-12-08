" ==============================================================
"  conf/recherche.vim : find (fichiers) et grep (texte)
" ==============================================================

" Fonctions : autoload/maconf/recherche.vim

set path=.,**
set wildignore+=*/node_modules/*,*/.git/*,*/venv/*,*/.venv/*,*/__pycache__/*
set wildignore+=*.o,*.a,*.so,*.pyc,*/bin/*,coverage.*

" Espace+f trouver · Espace+S en split · Espace+V en split vertical ·
" Espace+F dans un onglet · Espace+r fichiers récents
nnoremap <leader>f :find<Space>
nnoremap <leader>S :sfind<Space>
nnoremap <leader>V :vertical sfind<Space>
nnoremap <leader>F :tabfind<Space>
nnoremap <silent> <leader>r :call maconf#recherche#recents()<CR>

" :find en fuzzy (Vim 9.1+ : option findfunc). La liste des fichiers est
" refaite à chaque ligne de commande, jusqu'à g:maconf_find_profondeur
" niveaux de dossiers, sans les dossiers de g:maconf_find_ignorer.
if exists('+findfunc')
  let g:maconf_find_profondeur = 6
  let g:maconf_find_ignorer = ['.git', 'node_modules', 'venv', '.venv', '__pycache__', 'bin']
  set findfunc=maconf#recherche#fuzzy
  augroup fuzzy_find
    autocmd!
    autocmd CmdlineEnter : call maconf#recherche#ligne_entree()
    autocmd CmdlineChanged : call maconf#recherche#ligne_changee()
    autocmd CmdlineLeave : call maconf#recherche#ligne_sortie()
  augroup END
endif

if executable('rg')
  set grepprg=rg\ --vimgrep\ --smart-case
  set grepformat=%f:%l:%c:%m
else
  set grepprg=grep\ -rnIH\ --exclude-dir=.git\ --exclude-dir=node_modules\ --exclude-dir=venv\ --exclude-dir=.venv\ --exclude-dir=__pycache__\ --exclude-dir=bin\ $*\ .
  set grepformat=%f:%l:%m
endif

" Espace+G mot entier · Espace+g en visuel : texte exact · :Todo regex
nnoremap <leader>g :silent grep!<Space>
nnoremap <silent> <leader>G :call maconf#recherche#grep(expand('<cword>'), 'mot')<CR>
xnoremap <silent> <leader>g "zy:call maconf#recherche#grep(@z, 'litteral')<CR>
command! Todo call maconf#recherche#grep('TODO|FIXME|XXX|HACK', 'regex')

augroup quickfix_auto
  autocmd!
  autocmd QuickFixCmdPost [^l]* botright cwindow | redraw!
  autocmd QuickFixCmdPost l* lwindow | redraw!
augroup END
nnoremap <silent> ]q :cnext<CR>
nnoremap <silent> [q :cprevious<CR>
nnoremap <silent> <leader>co :botright copen<CR>
nnoremap <silent> <leader>cc :cclose<CR>

set tags=./tags;,tags
command! Ctags call maconf#recherche#ctags()
