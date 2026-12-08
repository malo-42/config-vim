" ==============================================================
"  conf/base.vim : options générales, souris, undo, terminal
" ==============================================================

set fileencoding=utf-8
set fileformats=unix,dos
set background=dark
filetype plugin indent on
syntax enable
silent! packadd! matchit          " % saute entre if/else, #if/#endif...

set belloff=all
set hidden                        " changer de buffer sans sauvegarder
set history=1000
set backspace=indent,eol,start
set autoread
set updatetime=250
" Séquences du terminal (clics, focus) : ne jamais les voir s'afficher
set timeoutlen=500 ttimeoutlen=100

" 1. Souris : protocole SGR, que Vim reconnaît sans ambiguïté
if has('mouse_sgr')
  set ttymouse=sgr
endif

" 2. Focus : le terminal n'envoie plus rien quand tu changes de fenêtre
let &t_fe = ''
let &t_fd = ''
set nrformats-=octal
set mouse=a
if has('clipboard')
  set clipboard=unnamedplus
endif

set number
set cursorline
set signcolumn=yes
set scrolloff=8 sidescrolloff=8
set wrap linebreak breakindent
let &showbreak = '↪ '
set display=lastline
set splitright splitbelow
silent! set splitkeep=screen
set wildmenu wildmode=longest:full,full
silent! set wildoptions=pum
set completeopt=menuone,noselect
set complete-=i
set shortmess+=c

set ignorecase smartcase
set incsearch hlsearch

set autoindent
set expandtab tabstop=4 shiftwidth=4 softtabstop=4

set nobackup nowritebackup noswapfile
if has('persistent_undo')
  let s:undodir = $HOME . '/.vim/undodir'
  if !isdirectory(s:undodir)
    call mkdir(s:undodir, 'p', 0700)
  endif
  let &undodir = s:undodir
  set undofile
endif

set showcmd showmode laststatus=2
set foldlevelstart=99

" Caractères invisibles : tabulations en guides, espaces de fin en « · »
set list
let &listchars = 'tab:│ ,trail:·,nbsp:␣'
silent! let &listchars .= ',leadmultispace:│   '
set fillchars=vert:│,fold:─
silent! let &fillchars .= ',eob: '   " pas de « ~ » après la fin du fichier

" Couleurs vraies (aussi dans tmux) + curseur selon le mode
if has('termguicolors')
  if &term =~# 'tmux' || &term =~# 'screen'
    let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
    let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
  endif
  set termguicolors
endif
let &t_SI = "\e[6 q"   " insertion : barre
let &t_SR = "\e[4 q"   " remplacement : souligné
let &t_EI = "\e[2 q"   " normal : bloc
