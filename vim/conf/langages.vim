" ==============================================================
"  conf/langages.vim : options lues par les fichiers de syntaxe et
"  d'indentation livrés avec Vim. Elles doivent exister avant
"  l'ouverture du premier fichier : le vimrc charge ce fichier tôt.
" ==============================================================

let g:python_highlight_all = 1
let g:python_indent = {
      \ 'open_paren': 'shiftwidth()',
      \ 'nested_paren': 'shiftwidth()',
      \ 'continue': 'shiftwidth()',
      \ 'closed_paren_align_last_line': v:false,
      \ }
let g:c_syntax_for_h = 1        " les .h sont du C
let g:python_recommended_style = 0  " l'indentation Python est réglée dans after/ftplugin
let c_space_errors = 1          " espaces de fin de ligne en rouge (norminette)
let c_no_curly_error = 1

let g:go_highlight_functions = 1             " nom des fonctions déclarées
let g:go_highlight_function_calls = 1        " appels de fonction
let g:go_highlight_function_parameters = 1   " paramètres et récepteurs
let g:go_highlight_fields = 1                " champs : x.Champ
let g:go_highlight_types = 1                 " type Nom struct, Nom{...}
let g:go_highlight_operators = 1
let g:go_highlight_extra_types = 1           " bytes.Buffer, io.Reader...
let g:go_highlight_format_strings = 1        " %v, %d, %w dans les chaînes
let g:go_highlight_build_constraints = 1     " //go:build
let g:go_highlight_generate_tags = 1         " //go:generate
let g:go_highlight_variable_declarations = 1 " x := ...
let g:go_highlight_string_spellcheck = 0
let g:go_fmt_on_save = 1                     " Espace+uf pour basculer
" let g:go_fmt_cmd = 'gofmt'                  " (dans ~/.vimrc.local) si goimports est lent
