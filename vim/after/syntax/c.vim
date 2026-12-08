" ==============================================================
"  after/syntax/c.vim : règles ajoutées au fichier de syntaxe de Vim.
"  Elles sont de premier niveau : elles ne s'appliquent jamais dans un
"  commentaire ni dans une chaîne. Les couleurs sont dans colors/maconf.vim.
" ==============================================================
syntax match cVariable    +\<\h\w*\>\%(['"]\)\@!+
syntax match cMacroConst  +\<_*\u[A-Z0-9_]\+\>\%(['"]\)\@!+
syntax match cCustomFunc  +\<\h\w*\>\ze\s*(+
syntax match cUserType    +\<[tseu]_\w\+\>+
syntax match cStructName  +\<\%(struct\|union\|enum\)\s\+\zs\h\w*+
syntax match cOpSym       "[-+*%=<>!&^~\x7c]\+"
syntax match cIncludeKw   +^\s*\zs\%(#\|%:\)\s*include\>+
syntax match cIncludePath +\%(include\s*\)\@<=[<"][^>"]*[>"]+
syntax keyword cMacroConst NULL
