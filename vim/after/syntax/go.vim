" ==============================================================
"  after/syntax/go.vim : règles ajoutées au fichier de syntaxe de Vim.
"  Elles sont de premier niveau : elles ne s'appliquent jamais dans un
"  commentaire ni dans une chaîne. Les couleurs sont dans colors/maconf.vim.
" ==============================================================
" Dans les commentaires : liens de doc [Nom], [pkg.Nom] et `code`
syntax match goDocLink +\[\*\=\%(\h\w*\.\)*\h\w*\]+ contained containedin=goComment
syntax match goDocCode +`[^`]\+`+ contained containedin=goComment
" Directives //go:embed, //go:noinline... (//go:build et //go:generate
" sont déjà gérées par syntax/go.vim)
syntax match goDirective +^//go:\%(build\|generate\)\@!\w\+.*$+
