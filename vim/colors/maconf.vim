" ==============================================================
"  colors/maconf.vim : le colorscheme de la config. La palette est
"  dans conf/couleurs.vim (g:maconf_palette). Comme le colorscheme
"  « default » de Vim, il part des couleurs par défaut, puis :
"  palette sémantique, liens des groupes de syntaxe, interface.
" ==============================================================

hi clear Normal
" palette sombre : les groupes qu'elle ne définit pas prennent aussi
" leur version pour fond sombre (« set bg& » remettait « light »)
set background=dark
hi clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'maconf'

let s:c = g:maconf_palette
let s:Hi = function('maconf#couleurs#hi')

" Groupe sémantique -> groupes de syntaxe qui en héritent
let s:links = {
      \ 'XKeyword': [
      \   'Statement', 'Conditional', 'Repeat', 'Label', 'Keyword', 'Exception',
      \   'PreProc', 'Include', 'Define', 'Macro', 'PreCondit', 'StorageClass',
      \   'Structure', 'Typedef',
      \   'pythonStatement', 'pythonConditional', 'pythonRepeat', 'pythonOperator',
      \   'pythonException', 'pythonInclude', 'pythonAsync',
      \   'cOperator', 'cIncludeKw',
      \   'goPackage', 'goImport', 'goVar', 'goConst', 'goDeclaration',
      \   'goDeclType', 'goTypeDecl', 'goStatement', 'goConditional',
      \   'goLabel', 'goRepeat',
      \   'makeStatement', 'makeSpecTarget', 'makePreCondit', 'makeDefine',
      \ ],
      \ 'XFunction': [
      \   'Function',
      \   'pythonFunction', 'pythonFunctionCall', 'pythonDecorator',
      \   'pythonDecoratorName', 'pyCall',
      \   'cCustomFunc',
      \   'goFunction', 'goFunctionCall',
      \   'makeTarget', 'gitcommitSummary',
      \ ],
      \ 'XVariable': [
      \   'Identifier',
      \   'pyVariable', 'pythonAttr', 'cVariable',
      \   'goVarDefs', 'goVarAssign', 'goField',
      \   'makeIdent', 'netrwPlain',
      \ ],
      \ 'XClass': [
      \   'Type',
      \   'pythonExceptions', 'pythonExClass', 'pythonClass',
      \   'pyClassName', 'pyClassBase', 'pyClassUse', 'pyBuiltinType',
      \   'cUserType', 'cStructName',
      \   'goType', 'goSignedInts', 'goUnsignedInts', 'goFloats', 'goComplexes',
      \   'goExtraType', 'goTypeName', 'goTypeConstructor', 'goReceiverType',
      \   'gitcommitBranch',
      \ ],
      \ 'XString': [
      \   'String', 'Character',
      \   'pythonString', 'pythonRawString', 'pythonFString', 'pythonRawFString',
      \   'pythonBytes', 'pythonRawBytes', 'pythonQuotes', 'pythonTripleQuotes',
      \   'pythonDocstring', 'cIncluded', 'cIncludePath',
      \   'goString', 'goRawString', 'goImportString', 'goCharacter',
      \   'makeString',
      \ ],
      \ 'XLiteral': [
      \   'Number', 'Float', 'Boolean', 'Constant',
      \   'pythonNumber', 'pythonFloat', 'pythonHexNumber', 'pythonOctNumber',
      \   'pythonBinNumber', 'pythonBoolean', 'pythonNone', 'pyBool', 'pyConstant',
      \   'cMacroConst',
      \   'goPredefinedIdentifiers', 'goBoolean',
      \ ],
      \ 'XComment': [
      \   'Comment', 'SpecialComment',
      \   'pythonComment', 'pythonDoctest', 'pythonDoctestValue',
      \   'goComment', 'goBuildCommentStart',
      \   'gitcommitComment',
      \ ],
      \ 'XOperator': [
      \   'Operator', 'Delimiter', 'pyOperator', 'cOpSym',
      \   'goOperator', 'goPointerOperator', 'goVarArgs',
      \ ],
      \ 'XSelf': [
      \   'pySelf', 'pythonClassVar',
      \   'goReceiverVar', 'goParamName',
      \ ],
      \ 'XSpecial': [
      \   'Special', 'SpecialChar', 'Tag', 'Debug',
      \   'pythonEscape', 'pythonStrFormat', 'pythonStrFormatting',
      \   'pythonStrTemplate', 'pythonBuiltin', 'pythonBuiltinFunc',
      \   'pythonBuiltinObj', 'pyDunder', 'cFormat', 'cSpecial',
      \   'goSpecialString', 'goFormatSpecifier', 'goEscapeOctal', 'goEscapeC',
      \   'goEscapeX', 'goEscapeU', 'goEscapeBigU', 'goBuiltins',
      \   'goGenerate', 'goGenerateVariables', 'goBuildKeyword',
      \   'goBuildDirectives', 'goDirective',
      \ ],
      \ 'XNormal': ['makeCommands'],
      \ 'XDocLink': ['goDocLink'],
      \ 'XDocCode': ['goDocCode'],
      \ 'XAdd': ['diffAdded'],
      \ 'XDel': ['diffRemoved'],
      \ 'XChg': ['diffChanged'],
      \ 'XFile': ['diffFile', 'diffNewFile', 'diffOldFile'],
      \ 'XDir': ['netrwDir'],
      \ }

" --- Palette sémantique ---
call s:Hi('XKeyword',  s:c.violet)
call s:Hi('XFunction', s:c.yellow)
call s:Hi('XVariable', s:c.sky)
call s:Hi('XClass',    s:c.green)
call s:Hi('XString',   s:c.orange)
call s:Hi('XLiteral',  s:c.pink)
call s:Hi('XComment',  s:c.comment, 'NONE', 'italic')
call s:Hi('XOperator', s:c.op)
call s:Hi('XSelf',     s:c.blue, 'NONE', 'italic')
call s:Hi('XSpecial',  s:c.cyan)
call s:Hi('XNormal',   s:c.fg)
call s:Hi('XDocLink',  s:c.sky,    'NONE', 'italic')
call s:Hi('XDocCode',  s:c.fg2,    'NONE', 'italic')
call s:Hi('XAdd',      s:c.green)
call s:Hi('XDel',      s:c.red)
call s:Hi('XChg',      s:c.yellow)
call s:Hi('XFile',     s:c.violet, 'NONE', 'bold')
call s:Hi('XDir',      s:c.sky,    'NONE', 'bold')

for [s:target, s:names] in items(s:links)
  for s:name in s:names
    execute 'highlight! link ' . s:name . ' ' . s:target
  endfor
endfor

" --- Interface ---
call s:Hi('Normal',       s:c.fg,      s:c.bg)
call s:Hi('NonText',      s:c.dim)
call s:Hi('EndOfBuffer',  s:c.bg,      s:c.bg)
call s:Hi('SpecialKey',   s:c.faint)
call s:Hi('Whitespace',   s:c.faint)
call s:Hi('LineNr',       s:c.dim)
call s:Hi('CursorLineNr', s:c.yellow,  s:c.bg1, 'bold')
call s:Hi('CursorLine',   'NONE',    s:c.bg1)
call s:Hi('CursorColumn', 'NONE',    s:c.bg1)
call s:Hi('ColorColumn',  'NONE',    s:c.bg2)
call s:Hi('SignColumn',   s:c.dim)
call s:Hi('FoldColumn',   s:c.dim)
call s:Hi('Folded',       s:c.comment, s:c.bg1, 'italic')
call s:Hi('VertSplit',    s:c.faint,   s:c.bg)
call s:Hi('WinSeparator', s:c.faint,   s:c.bg)
call s:Hi('StatusLine',   s:c.fg2,     s:c.bg2)
call s:Hi('StatusLineNC', s:c.dim,     s:c.bg1)
call s:Hi('StatusLineTerm',   s:c.fg2, s:c.bg2)
call s:Hi('StatusLineTermNC', s:c.dim, s:c.bg1)
call s:Hi('StlMode',      s:c.bg,      s:c.violet, 'bold')
call s:Hi('StlPos',       s:c.bg,      s:c.sky,    'bold')
call s:Hi('StlWarn',      s:c.bg,      s:c.red,    'bold')
call s:Hi('StlBranch',    s:c.green,   s:c.bg2,    'bold')
call s:Hi('StlAjout',     s:c.green,   s:c.bg2)
call s:Hi('StlModif',     s:c.yellow,  s:c.bg2)
call s:Hi('StlSuppr',     s:c.red,     s:c.bg2)
call s:Hi('TabLine',      s:c.fg2,     s:c.bg2)
call s:Hi('TabLineSel',   s:c.bg,      s:c.sky,    'bold')
call s:Hi('TabLineFill',  s:c.dim,     s:c.bg1)
call s:Hi('TabPage',      s:c.fg2,     s:c.faint)
call s:Hi('TabPageSel',   s:c.bg,      s:c.violet, 'bold')
call s:Hi('Visual',       'NONE',    s:c.sel)
call s:Hi('Search',       s:c.bg,      s:c.yellow)
call s:Hi('IncSearch',    s:c.bg,      s:c.orange, 'bold')
call s:Hi('CurSearch',    s:c.bg,      s:c.orange, 'bold')
call s:Hi('MatchParen',   s:c.pink,    '#3a2450', 'bold')
call s:Hi('Pmenu',        s:c.fg,      '#15151f')
call s:Hi('PmenuSel',     s:c.bg,      s:c.sky,    'bold')
call s:Hi('PmenuSbar',    'NONE',    s:c.bg2)
call s:Hi('PmenuThumb',   'NONE',    s:c.dim)
call s:Hi('PopupBorder',  s:c.dim,     '#15151f')
call s:Hi('WildMenu',     s:c.bg,      s:c.yellow, 'bold')
call s:Hi('QuickFixLine', 'NONE',    s:c.sel)
call s:Hi('qfFileName',   s:c.violet)
call s:Hi('qfLineNr',     s:c.dim)
call s:Hi('Directory',    s:c.sky)
call s:Hi('Title',        s:c.violet,  'NONE',   'bold')
call s:Hi('ErrorMsg',     s:c.red,     'NONE',   'bold')
call s:Hi('WarningMsg',   s:c.yellow)
call s:Hi('ModeMsg',      s:c.green,   'NONE',   'bold')
call s:Hi('MoreMsg',      s:c.green)
call s:Hi('Question',     s:c.green)
call s:Hi('Todo',         s:c.bg,      s:c.yellow, 'bold')
call s:Hi('Error',        '#ffffff', '#b3243f')
call s:Hi('Underlined',   s:c.sky,     'NONE',   'underline')
call s:Hi('Conceal',      s:c.dim)

" --- Couleurs du terminal intégré ---
let g:terminal_ansi_colors = [
      \ s:c.bg1,    s:c.red,    s:c.green,  s:c.yellow,
      \ s:c.sky,    s:c.violet, s:c.cyan,   s:c.fg2,
      \ s:c.dim,    s:c.red,    s:c.green,  s:c.yellow,
      \ s:c.blue,   s:c.pink,   s:c.cyan,   s:c.fg,
      \ ]
call s:Hi('Terminal',     s:c.fg,      s:c.bg)

" --- Diff (revue de code) ---
call s:Hi('DiffAdd',      'NONE',    '#0f3d22')
call s:Hi('DiffChange',   'NONE',    '#1b2a4a')
call s:Hi('DiffDelete',   '#7a2a3a', '#3a1520')
call s:Hi('DiffText',     'NONE',    '#2f5fb3', 'bold')

" --- Signes dans la marge (git, couverture des tests) ---
call s:Hi('SignAjout',    s:c.green)
call s:Hi('SignModif',    s:c.yellow)
call s:Hi('SignSuppr',    s:c.red)

" --- Orthographe ---
call s:Hi('SpellBad',     'NONE', 'NONE', 'undercurl')
call s:Hi('SpellCap',     'NONE', 'NONE', 'undercurl')
call s:Hi('SpellRare',    'NONE', 'NONE', 'undercurl')
call s:Hi('SpellLocal',   'NONE', 'NONE', 'undercurl')
execute 'highlight SpellBad   guisp=' . s:c.red
execute 'highlight SpellCap   guisp=' . s:c.yellow
execute 'highlight SpellRare  guisp=' . s:c.pink
execute 'highlight SpellLocal guisp=' . s:c.cyan
unlet s:target s:names s:name
