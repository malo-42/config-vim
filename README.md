# vim-config

Ma configuration Vim pour le C (norme 42), le Python, le Go et les Makefile : un fichier commun et un fichier par langage, sans aucun plugin.
Les mêmes commandes (`:Lint`, `:Format`, `:Run`, `:Build`, `:Test`) marchent dans tous les langages et lancent les bons outils.

## Installation

```sh
git clone git@github.com:malo-42/config-vim.git vim-config
cd vim-config
make
```

`make` sauvegarde ta config actuelle, copie les fichiers dans `~/.vimrc` et `~/.vim/`, puis vérifie que Vim démarre sans erreur avec un fichier de chaque langage. Tout se passe dans ton dossier personnel : **aucun `sudo`, rien à installer**.

**Rien à relancer ensuite** : Vim relit sa config à chaque lancement, donc le prochain `vim` utilise la nouvelle. Dans un Vim déjà ouvert : `:source ~/.vimrc` (les fonctions déjà utilisées gardent leur ancienne version jusqu'au prochain lancement). Le terminal n'a pas besoin d'être relancé, puisque rien ici ne dépend d'une variable d'environnement.

| Commande | Effet |
| :--- | :--- |
| `make` | `install` puis `check` |
| `make install` | sauvegarde puis copie les fichiers |
| `make link` | comme `install`, mais avec des liens vers le dépôt : un `git pull` suffit ensuite pour mettre à jour |
| `make check` | vérifie que Vim démarre sans erreur (Go, C, Python, Makefile) |
| `make uninstall` | retire les fichiers installés et remet exactement la config d'avant |
| `make deps` | liste les outils présents (✔) ou absents (✘) sur ce poste, sans rien installer |
| `make verify` | vérifie que les fichiers correspondent à `MD5SUMS.txt` |
| `make sums` | régénère `MD5SUMS.txt` après une modification |
| `make help` | liste les cibles |

**Sauvegarde** : avant de remplacer un fichier, `make` le copie une seule fois dans `~/.vim-config-backup/<date>/`. Relancer `make` ne refait pas de sauvegarde et ne touche pas aux fichiers déjà à jour. Le reste de ton `~/.vim` (couleurs, autres réglages) n'est jamais effacé.

Pour essayer sans toucher à ta config : `make PREFIX=/tmp/essai`, puis `HOME=/tmp/essai vim`.

## Dépendances

`make deps` affiche ce qui est présent sur le poste. Seul Vim est obligatoire. Quand un outil manque, la commande qui l'utilise le signale (« mypy introuvable, ignoré ») et continue avec les autres.

| Outil | Sert à | Si absent | Installer sans droits d'administration |
| :--- | :--- | :--- | :--- |
| `vim` 8.2+ | tout | obligatoire | (déjà installé) |
| `git` | branche dans la barre d'état, revue Git, signes dans la marge | pas de branche ni de signes | (déjà installé) |
| `make` | installer cette config ; `:Build` / `:Test` en C | installer à la main : copier `vimrc` en `~/.vimrc` et le dossier `vim/` en `~/.vim/` | (déjà installé) |
| `cc` | `:Lint`, `:Build`, `:Run` en C | étape ignorée | (déjà installé) |
| `python3` | `:Run`, `:Build`, `:Test`, `K` en Python (celui du venv du projet s'il y en a un) | commandes Python indisponibles | (déjà installé) |
| `norminette` | `:Lint` et `:Norm` en C | étape ignorée | `python3 -m pip install --user norminette` |
| `flake8` | `:Lint` en Python | étape ignorée | `python3 -m pip install --user flake8` |
| `mypy` | `:Lint` en Python | étape ignorée | `python3 -m pip install --user mypy` |
| `pytest` | `:Test` en Python | `unittest` à la place | `python3 -m pip install --user pytest` |
| `go` (+ `gofmt`, `go vet`) | tout le Go | commandes Go indisponibles | archive officielle de go.dev décompressée dans `~/.local/go` |
| `goimports` | formatage Go avec ajout des imports | `gofmt` à la place | `go install golang.org/x/tools/cmd/goimports@latest` |
| `golangci-lint` | `:Lint` en Go | `staticcheck`, sinon ignoré | `go install github.com/golangci/golangci-lint/v2/cmd/golangci-lint@latest` |
| `staticcheck` | `:Lint` en Go (si pas de golangci-lint) | ignoré | `go install honnef.co/go/tools/cmd/staticcheck@latest` |
| `gopls` | `gd`, `gr`, `:Rename` en Go | `gd` de Vim (dans le fichier) ; `gr` et `:Rename` indisponibles | `go install golang.org/x/tools/gopls@latest` |
| `c_formatter_42` | `:Format` en C | message « introuvable » | `python3 -m pip install --user c-formatter-42` |
| `rg` (ripgrep) | find et grep plus rapides | `grep -rnI` à la place | binaire officiel (GitHub de ripgrep) copié dans `~/.local/bin` |
| `ctags` | `:Ctags`, `Ctrl+]` | message « introuvable » | rarement nécessaire |
| `xclip` / `xsel` / `wl-copy` | copier-coller avec le système quand Vim n'a pas `+clipboard` | séquence OSC 52, sinon copie dans Vim seulement | souvent déjà installé |

Les outils installés avec `pip --user` vont dans `~/.local/bin`, ceux de `go install` dans `~/go/bin`. Ajoute-les à ton `PATH` une fois pour toutes :

```sh
echo 'export PATH="$PATH:$HOME/.local/bin:$HOME/go/bin:$HOME/.local/go/bin"' >> ~/.bashrc
source ~/.bashrc
```

## Organisation

```
vimrc                         -> ~/.vimrc        point d'entrée : charge les fichiers de vim/conf/
vim/conf/base.vim             -> ~/.vim/…        options générales, souris, undo, terminal
vim/conf/langages.vim                            options lues par les syntaxes de Vim (Python, C, Go)
vim/conf/couleurs.vim                            palette, puis colorscheme maconf
vim/conf/commandes.vim                           :Lint :Format :Run…, autocmds communs
vim/conf/barre.vim                               barre d'état
vim/conf/mappings.vim                            mappings de base
vim/conf/buffers.vim                             barre du haut, buffers et onglets
vim/conf/fenetres.vim                            fenêtres, terminal, explorateur
vim/conf/recherche.vim                           find, grep, quickfix
vim/conf/edition.vim                             commenter, espaces de fin, copier-coller
vim/conf/revue.vim                               revue de code avec git
vim/conf/bascules.vim                            bascules Espace+u…, aide
vim/colors/maconf.vim                            les couleurs : liens des groupes, interface
vim/autoload/maconf.vim                          fonctions partagées (langages, terminal)
vim/autoload/maconf/<thème>.vim                  fonctions de vim/conf/<thème>.vim
vim/after/ftplugin/c.vim      -> ~/.vim/…        réglages et commandes du C
vim/after/ftplugin/python.vim                    … du Python
vim/after/ftplugin/go.vim                        … du Go
vim/after/ftplugin/make.vim                      … des Makefile
vim/after/syntax/{c,python,go}.vim               règles de syntaxe ajoutées
outils/installer.sh                              utilisé par le Makefile
LICENSE, CHANGELOG.md, MD5SUMS.txt               licence MIT, historique, sommes de contrôle
.gitattributes, .editorconfig, .gitignore        fins de ligne Unix, style, fichiers ignorés
```

Où ajouter un réglage :
- **pour tous les fichiers** : le fichier de `vim/conf/` du thème (raccourcis de buffers dans `buffers.vim`, grep dans `recherche.vim`…). `vim/conf/` ne contient que des réglages (`set`, `map`, `command`, `autocmd`) ; une fonction va dans `vim/autoload/maconf/<thème>.vim`, sous le nom `maconf#<thème>#<nom>()`, et Vim ne la lit qu'au premier appel ;
- **pour un seul langage** : `vim/after/ftplugin/<langage>.vim`, en local au buffer (`setlocal`, `nnoremap <buffer>`, `command! -buffer`). Vim charge ce fichier à chaque ouverture d'un fichier de ce langage, et jamais pour les autres ;
- **une couleur** : la palette est dans `vim/conf/couleurs.vim`, les groupes y sont liés dans `vim/colors/maconf.vim` ; `vim/after/syntax/` ne contient que des règles de reconnaissance ;
- **sur une seule machine** : `~/.vimrc.local`, chargé à la fin s'il existe.

## Commandes uniformes

| Commande | Raccourci | C (norme 42) | Python | Go |
| :--- | :--- | :--- | :--- | :--- |
| `:Lint` | `Espace+cm` | norminette, puis `cc -Wall -Wextra -Werror -fsyntax-only` | flake8 puis mypy, puis suppression de `.mypy_cache` et `__pycache__` dans le projet | gofmt, `go vet`, puis golangci-lint (sinon staticcheck) |
| `:Format` | `Espace+cf` | c_formatter_42 | aucun (flake8 et mypy seulement) | goimports, sinon gofmt |
| `:Run` | `Espace+cr` | compile le fichier puis l'exécute | `python3` | `go run .` |
| `:Build` | `Espace+cb` | `make` (sinon compile le fichier) | vérifie que le fichier compile | `go build ./...` |
| `:Test` | `Espace+ct` | `make test` | pytest (sinon unittest), tout le projet | `go test -race ./...` |
| `:TestPkg` | `Espace+cT` | — | tests du fichier courant | tests du package courant |

Les résultats vont dans la **quickfix**, avec le nom de l'outil devant chaque ligne (`[norminette]`, `[mypy]`…). Chaque ligne signalée a aussi un `●` rouge dans la marge (qui passe avant le signe git) ; son message s'affiche en bas quand le curseur s'arrête dessus, et le `●` part dès que le texte de la ligne change, ou au `:Lint` suivant. La quickfix s'ouvre seule s'il y a quelque chose à voir ; `]q` / `[q` pour naviguer. Les tests s'affichent dans un terminal en bas. Les caches Python ne sont supprimés que sous la racine du projet (dossier qui contient `.git`), jamais dans un environnement virtuel.

En plus :
- **C** : `:Norm` (`Espace+cn`) lance seulement norminette ;
- **Python** : si le projet a un environnement virtuel (`.venv/` ou `venv/`, cherché en remontant depuis le fichier), `:Run`, `:Build`, `:Test` et `K` utilisent son Python, flake8 et mypy le sien s'ils y sont, et mypy voit ses paquets ; `K` affiche la documentation (`pydoc`) du mot sous le curseur ; `Espace+cs` lance le test sous le curseur (pytest : `fichier::Classe::test_x`, unittest : seulement dans une classe) ;
- **Go** : formatage automatique à chaque enregistrement (`Espace+uf` pour le couper) ; `K` affiche la documentation (`go doc`) du mot sous le curseur ; `Espace+cs` lance le test sous le curseur ; `Espace+ca` passe de `carte.go` à `carte_test.go` et inversement ; `iferr` puis Espace écrit `if err != nil { return err }` ;
- **Go, avec gopls** : `gd` va à la définition (aussi dans un autre fichier ou package), `gr` met toutes les utilisations dans la quickfix, `Espace+cR` (ou `:Rename nom`) renomme partout. Les fichiers sont enregistrés avant, car gopls lit le disque ; le renommage est refusé si un autre fichier Go n'est pas enregistré ;
- **Go, couverture** : `Espace+cv` (`:Cover`) lance `go test -coverprofile` sur le package et marque la marge : `▌` vert pour les lignes exécutées par les tests, `▌` rouge pour les autres. Encore `Espace+cv` pour effacer ;
- **Go, tags de struct** : `:StructTags` ajoute `json:"nom"` aux champs exportés de la struct sous le curseur (`UserID` → `user_id`) ; `:StructTags yaml` pour une autre clé. Les champs déjà tagués, intégrés ou à plusieurs noms ne changent pas.

## Raccourcis

### L'essentiel

| Raccourci | Action |
| :--- | :--- |
| `Espace+f` | trouver un fichier dans le projet |
| `Espace+e` | ouvrir / fermer l'explorateur |
| `Espace+t` | ouvrir / fermer **le même** terminal en bas |
| `Tab` / `Shift+Tab` | onglet suivant / précédent |
| clic dans la barre du haut | afficher ce buffer, ou aller à cet onglet |
| `Ctrl+C` / `Ctrl+V` | copier la sélection / coller |
| `Espace+H` | bulle avec les raccourcis principaux |

### Onglets (`Espace+a…`)

| Raccourci | Action |
| :--- | :--- |
| `Tab` / `Shift+Tab` | onglet suivant / précédent |
| `Espace+a1..9` | aller à l'onglet n° 1 à 9 |
| `Espace+an` / `Espace+ac` / `Espace+ao` | nouvel onglet / fermer l'onglet / fermer les autres |
| `Espace+ab` | ouvrir le buffer courant dans un nouvel onglet |
| `Espace+ah` / `Espace+al` | déplacer l'onglet à gauche / à droite |
| `Espace+at` | terminal dans un nouvel onglet |

Dans un terminal, `Tab` et `Ctrl+I` envoient la même touche : le saut avant dans l'historique des positions (normalement `Ctrl+I`) est donc sur **`Ctrl+N`**. `Ctrl+O` reste le saut arrière.

### Souris et copier-coller

| Action | Effet |
| :--- | :--- |
| clic gauche sur un buffer (barre du haut) | affiche ce buffer |
| clic milieu sur un buffer | ferme ce buffer (s'il est enregistré) |
| clic sur un numéro d'onglet (à droite) | va à cet onglet |
| glisser / double-clic / triple-clic | sélectionne du texte / un mot / une ligne |
| `Ctrl+C` ou `Espace+y` *(visuel)* | copie la sélection |
| `Ctrl+X` *(visuel)* | coupe la sélection |
| `Ctrl+V` ou `Espace+p` | colle (modes normal, insertion, visuel, commande) |
| `Ctrl+Q` | mode visuel bloc (remplace l'ancien `Ctrl+V`) |
| `Shift` + glisser | sélection du terminal lui-même, sans passer par Vim |

Le texte copié va dans le presse-papiers du système : directement si Vim a `+clipboard` (`vim --version`), sinon par `wl-copy`, `xclip`, `xsel`, `pbcopy` ou `clip.exe`, sinon par la séquence OSC 52 que la plupart des terminaux récents comprennent. Il reste toujours dans Vim, donc `Ctrl+V` recolle au moins ce qui vient d'être copié. `Ctrl+V` colle aussi ce qui a été copié ailleurs (navigateur…) quand Vim a `+clipboard` ou qu'un outil de lecture (`wl-paste`, `xclip`, `xsel`, `pbpaste`) est présent.

### Buffers

| Raccourci | Action |
| :--- | :--- |
| `H` / `L` | buffer précédent / suivant |
| `Espace+1..9` | aller au buffer n° 1 à 9 |
| `Espace+Espace` | dernier buffer consulté |
| `Espace+b` / `Espace+B` | choisir un buffer par son nom / dans la liste |
| `Espace+x` / `Espace+X` | fermer le buffer / fermer les autres (non modifiés) |

### Fenêtres et terminal

| Raccourci | Action |
| :--- | :--- |
| `Ctrl+h/j/k/l` | fenêtre voisine (aussi depuis le terminal et l'explorateur) |
| `Espace+-` / `Espace+\|` | split horizontal / vertical |
| `Ctrl+Flèches` | redimensionner |
| `Espace+=` / `Espace+z` | égaliser / zoomer (puis restaurer) |
| `Espace+t` | ouvrir / fermer le terminal du bas (il garde son historique) |
| `Espace+T` | nouveau terminal en split vertical |
| `Échap Échap` | mode normal dans le terminal (puis `Espace+t` pour le cacher) |

Le terminal s'ouvre dans le dossier du fichier, n'apparaît pas dans la barre des buffers et se ferme avec `exit`.

### Find et grep

| Raccourci | Action |
| :--- | :--- |
| `Espace+f` | trouver un fichier et l'ouvrir |
| `Espace+S` / `Espace+V` / `Espace+F` | … dans un split / un split vertical / un onglet |
| `Espace+r` | fichiers récents |
| `Espace+g` | chercher un motif dans le projet (en visuel : le texte sélectionné) |
| `Espace+G` | chercher le mot sous le curseur |
| `]q` / `[q` | résultat suivant / précédent |
| `Espace+co` / `Espace+cc` | ouvrir / fermer la quickfix |
| `Espace+s` | remplacer le mot sous le curseur (ou la sélection), avec confirmation |
| `Espace+h` | effacer la surbrillance de recherche |
| `:Todo` | lister les TODO, FIXME, XXX et HACK du projet |

### Édition

| Raccourci | Action |
| :--- | :--- |
| `Espace+/` ou `gcc` / `gc` *(visuel)* | commenter / décommenter |
| `Espace+cw` | supprimer les espaces en fin de ligne |
| `Espace+i` | réindenter tout le fichier |
| `J` / `K` *(visuel)* | déplacer les lignes sélectionnées |

### Revue Git et diagnostic

Dans la marge, par rapport au dernier commit : `▎` vert ligne ajoutée, `▎` jaune ligne modifiée, `▁` rouge lignes supprimées juste en dessous (`▔` : au début du fichier). Mis à jour pendant la frappe ; rien hors d'un dépôt ni pour un fichier non suivi. La barre d'état en fait le résumé à côté de la branche : `⎇ main +3 ~1 -2` (lignes ajoutées en vert, modifiées en jaune, supprimées en rouge ; un chiffre à zéro n'est pas affiché).

| Raccourci | Action |
| :--- | :--- |
| `Espace+oc` / `Espace+ob` | ouvrir les fichiers modifiés (vs `HEAD` / vs une branche) |
| `Espace+oa` | ouvrir tous les fichiers du dépôt |
| `Espace+od` / `Espace+oD` / `Espace+oq` | diff avec `HEAD` / avec une référence / fin du diff |
| `]h` / `[h` | changement suivant / précédent depuis le dernier commit |
| `Espace+yp` / `Espace+yl` | copier `chemin` / `chemin:ligne` |
| `Espace+un` `uw` `us` `ul` `ug` | numéros relatifs, retour à la ligne, orthographe, caractères invisibles, signes git |
| `Espace+?` | groupe de syntaxe sous le curseur |

## Palette

| Élément | Couleur |
| :--- | :--- |
| mots-clés, contrôle, `#include`, `package`, `func`, `def` | violet `#c792ea` |
| fonctions et appels | jaune `#ffd866` |
| variables, attributs, champs | bleu ciel `#82d4ff` |
| types, classes, structs | vert `#5af78e` |
| chaînes, docstrings | orange `#ffab70` |
| nombres, `nil` / `None` / `NULL`, constantes | rose `#ff7eb6` |
| `%d` `%v` `\n`, builtins (`len`, `print`) | cyan `#56e0e0` |
| `self`, `cls`, récepteur Go, **paramètres, dans tout le corps de la fonction** | bleu italique `#6cb6ff` |
| commentaires | gris bleuté italique |

## Personnalisation

Dans `~/.vimrc.local` (chargé à la fin, jamais écrasé par `make`) :

```vim
let g:go_fmt_cmd = 'gofmt'   " formateur Go forcé (goimports peut être lent)
let g:go_fmt_on_save = 0     " pas de formatage Go à l'enregistrement
let g:maconf_find_profondeur = 4   " Espace+f : niveaux de dossiers parcourus (6 par défaut)
```

## Dépannage

- **Des dizaines d'erreurs au démarrage** : fins de ligne Windows dans les fichiers. Corrige avec `sed -i 's/\r$//' ~/.vimrc ~/.vim/*/*.vim ~/.vim/*/*/*.vim`, ou récupère le dépôt avec `git clone` plutôt qu'un copier-coller.
- **Vérifier une copie** : compare le `md5sum` de tes fichiers avec ceux fournis avec l'archive.
- **Une couleur suspecte** : place le curseur dessus et tape `Espace+?` pour voir son groupe de syntaxe.
- **Enregistrer un fichier Go est lent** : c'est souvent goimports. `Espace+uf` coupe le formatage ; `let g:go_fmt_cmd = 'gofmt'` le garde avec gofmt, plus rapide.
- **Une commande dit qu'un outil est introuvable** : `make deps`, puis le tableau des dépendances.
- **`Ctrl+V` ne colle pas ce qui vient du navigateur** : Vim n'a pas `+clipboard` et aucun outil de lecture n'est installé (`make deps`). Colle avec le raccourci du terminal (souvent `Ctrl+Shift+V`), ou installe `vim-gtk3` / `xclip` si tu en as le droit.
- **La copie n'arrive pas dans le presse-papiers sous tmux** : ajoute `set -g set-clipboard on` dans `~/.tmux.conf`.
- **Les clics dans la barre du haut ne font rien** : il faut Vim 8.2.1978 ou plus récent (`vim --version`).

## Licence

[MIT](LICENSE) : tu peux utiliser, copier, modifier et redistribuer cette config librement, en gardant la mention de copyright.
