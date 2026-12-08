" ==============================================================
"  autoload/maconf/aide.vim : :Aide (bulle des raccourcis) et
"  :SynGroup. Réglages et raccourcis : conf/bascules.vim
" ==============================================================

" :SynGroup (Espace+?) : groupes de syntaxe sous le curseur, du plus
" général au plus précis, puis le groupe de couleur final
function! maconf#aide#syntaxe() abort
  let pile = map(synstack(line('.'), col('.')), 'synIDattr(v:val, "name")')
  let final = synIDattr(synIDtrans(synID(line('.'), col('.'), 1)), 'name')
  echo empty(pile) ? 'Aucun groupe de syntaxe ici'
        \ : join(pile, ' > ') . '  →  ' . (empty(final) ? 'Normal' : final)
endfunction

" Texte de :Aide : à tenir à jour avec les raccourcis
let s:aide = [
      \ 'Essentiel  Espace+f trouver   Espace+e explorateur   Espace+t terminal',
      \ 'Onglets    Tab / Shift+Tab   Espace+a1..9   an nouveau  ac fermer  ab buffer  ah / al',
      \ 'Buffers    H / L   Espace+1..9   Espace+Espace dernier   Espace+x / X fermer',
      \ 'Fenêtres   Ctrl+hjkl   Espace+- / Espace+| split   Espace+z zoom   Espace+= égaliser',
      \ 'Find       Espace+S split  V vertical  F onglet  r récents   Terminal : T vertical  at onglet',
      \ 'Grep       Espace+g motif / sélection   Espace+G mot   ]q [q   Espace+co / cc',
      \ 'Code       Espace+cm lint  cf format  cr run  cb build  ct test  cT tests du package',
      \ 'Python     K doc  Espace+cs test sous le curseur  (venv du projet utilisé)',
      \ 'Go         K doc  Espace+cs test  ca ↔ _test.go  cv couverture  iferr  uf  :StructTags',
      \ 'Go gopls   gd définition  gr utilisations  Espace+cR renommer',
      \ 'Édition    Espace+/ commenter   Espace+s remplacer   Espace+cw espaces   Ctrl+N saut avant',
      \ 'Souris     clic en haut : buffer / onglet  (milieu : fermer)   Ctrl+C copier  X couper  V coller',
      \ 'Git        Espace+oc modifiés  ob vs branche  od diff  oq fin  ]h [h  ug signes  yl chemin:ligne  ? syntaxe',
      \ ]

" Ferme la bulle à la première vraie touche (ignore les codes du terminal)
function! s:AideFiltre(id, key) abort
  if a:key[0] ==# "\x80"
    return 0
  endif
  call popup_close(a:id)
  return 1
endfunction

function! maconf#aide#afficher() abort
  if exists('*popup_create')
    call popup_create(s:aide, {'title': ' Raccourcis (une touche pour fermer) ',
          \ 'pos': 'center', 'border': [], 'padding': [0, 1, 0, 1],
          \ 'borderchars': ['─', '│', '─', '│', '╭', '╮', '╯', '╰'],
          \ 'highlight': 'Pmenu', 'borderhighlight': ['PopupBorder'],
          \ 'mapping': 0, 'filter': function('s:AideFiltre')})
  else
    echo join(s:aide, "\n")
  endif
endfunction
