" ==============================================================
"  after/syntax/python.vim : règles ajoutées au fichier de syntaxe de Vim.
"  Elles sont de premier niveau : elles ne s'appliquent jamais dans un
"  commentaire ni dans une chaîne. Les couleurs sont dans colors/maconf.vim.
" ==============================================================
silent! syntax clear pythonFunction
silent! syntax clear pythonClass
syntax match pyVariable  +\<\h\w*\>\%(['"]\)\@!+
syntax match pyConstant  +\<_*\u[A-Z0-9_]\+\>\%(['"]\)\@!+
syntax match pyCall      +\<\h\w*\>\ze\s*(+
syntax match pyClassUse  +\<_*\u\w*\l\w*\>\%(['"]\)\@!+
syntax match pyClassName +\<class\s\+\zs\h\w*+
syntax match pyClassBase +\%(\<class\s\+\h\w*\s*([^)]*\)\@80<=\<\h\w*\>\%(\s*=\)\@!+
syntax match pyDunder    +\<__\h\w*__\>+
syntax match pyOperator  "[-+*/%=<>!&^~\x7c]\+"
syntax keyword pyBuiltinType int float str bool bytes bytearray complex list tuple dict set frozenset object type range slice memoryview
syntax keyword pyBool True False None
syntax keyword pySelf self cls
