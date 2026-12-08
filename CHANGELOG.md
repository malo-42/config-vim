# Journal des modifications

Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/).

## [Non publié]

### Ajouté
- Signes git dans la marge (ligne ajoutée, modifiée, supprimée depuis le dernier commit), mis à jour pendant la frappe ; `]h` / `[h` pour passer d'un changement à l'autre, `Espace+ug` pour les cacher.
- Python : le venv du projet (`.venv/` ou `venv/`) est utilisé par `:Run`, `:Build`, `:Test`, `:Lint` (mypy voit ses paquets) et `K` ; `Espace+cs` lance le test sous le curseur ; `K` affiche `pydoc`.
- Lint dans la marge : `●` rouge sur chaque ligne signalée par `:Lint`, `:Build` ou `:Norm`, message en bas quand le curseur s'arrête dessus ; le signe part quand la ligne change.
- Barre d'état : résumé des changements depuis le dernier commit à côté de la branche (`+3 ~1 -2`).
- Go : `Espace+cv` (`:Cover`), couverture des tests dans la marge ; avec gopls, `gd` (définition), `gr` (utilisations dans la quickfix), `Espace+cR` / `:Rename` (renommer partout) ; `:StructTags [clé]` ajoute les tags `json` (ou autre) aux champs d'une struct.

### Corrigé
- `background` restait à `light` alors que la config règle `dark` : le colorscheme le remettait à sa valeur par défaut (`set bg&`, repris du colorscheme `default`). Les groupes que la palette ne définit pas (`Ignore`, `Added`, barre d'outils) prenaient leur version pour fond clair, sur fond noir.
- Les raccourcis propres au C et au Go (`K`, `Espace+cs`, `Espace+cn`…) n'étaient pas retirés quand le type de fichier change : l'espace avant `|` dans `nunmap <buffer> K | …` faisait partie de la touche.

### Modifié
- Le `vimrc` (1372 lignes) est découpé : il ne fait plus que charger, dans l'ordre, un fichier par thème de `vim/conf/` (réglages seulement : `set`, `map`, `command`, `autocmd`). Les fonctions passent dans `vim/autoload/maconf/<thème>.vim` (`maconf#<thème>#<nom>()`), lues au premier appel. Les raccourcis, les options et les couleurs sont les mêmes qu'avant.
- Les couleurs deviennent un vrai colorscheme, `vim/colors/maconf.vim` ; la palette reste réglable dans `vim/conf/couleurs.vim` (`g:maconf_palette`). Conséquence : `:colorscheme autre` change vraiment les couleurs, au lieu d'être recouvert par celles de la config.
- La profondeur et les dossiers ignorés de `Espace+f` sont réglables dans `~/.vimrc.local` : `g:maconf_find_profondeur`, `g:maconf_find_ignorer`.

## [1.1.0] - 2026-12-06

### Ajouté
- Barre du haut cliquable : clic gauche sur un buffer pour l'afficher, clic milieu pour le fermer, clic sur un numéro d'onglet pour y aller.
- Copier-coller à la souris : sélection en glissant, `Ctrl+C` copier, `Ctrl+X` couper, `Ctrl+V` coller (aussi `Espace+y` / `Espace+p`), avec le presse-papiers du système (`+clipboard`, sinon wl-copy, xclip, xsel, pbcopy, clip.exe, sinon OSC 52).
- `Ctrl+Q` pour le mode visuel bloc (anciennement `Ctrl+V`).
- Commande `:SynGroup` (`Espace+?`), annoncée mais absente.
- `LICENSE` (MIT), `CHANGELOG.md`, `.gitignore`, `.gitattributes`, `.editorconfig`.
- Cibles `make sums` (régénère `MD5SUMS.txt`) et `make verify` (vérifie les fichiers).

### Corrigé
- `mapleader` était défini après les raccourcis `Espace+cm`, `cf`, `cr`, `cb`, `ct`, `cT` : ils répondaient à `\` au lieu d'Espace.
- Un nom de fichier trop long faisait déborder la barre du haut : il est maintenant coupé.
- Quickfix de `:Lint` : deux erreurs identiques sur deux fichiers différents n'étaient affichées qu'une fois.
- `outils/installer.sh` réécrit (sauvegarde unique, `link`, `check` qui détecte vraiment les erreurs, `uninstall`, `deps`) et protégé contre les fins de ligne Windows.

## [1.0.0]

- Première version : tronc commun, C (norme 42), Python, Go, Makefile ; commandes `:Lint`, `:Format`, `:Run`, `:Build`, `:Test`.
