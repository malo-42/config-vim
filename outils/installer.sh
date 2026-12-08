#!/usr/bin/env bash
# ==============================================================
#  outils/installer.sh : installation de la config Vim
#  Appelé par le Makefile. Tout se passe dans PREFIX (par défaut
#  ton dossier personnel) : aucun sudo, rien à installer.
#
#  installer.sh install   PREFIX   sauvegarde puis copie
#  installer.sh link      PREFIX   sauvegarde puis liens vers le dépôt
#  installer.sh check     PREFIX   Vim démarre-t-il sans erreur ?
#  installer.sh uninstall PREFIX   retire et remet la config d'avant
#  installer.sh deps               outils présents / absents
# ==============================================================
set -euo pipefail

DEPOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ACTION="${1:-}"
PREFIX="${2:-$HOME}"
PREFIX="${PREFIX%/}"
SAUVEGARDES="$PREFIX/.vim-config-backup"
# fichier qui pointe vers la sauvegarde de la config d'origine
ORIGINE="$SAUVEGARDES/ORIGINE"

if [ -t 1 ]; then
  VERT=$'\e[32m' ROUGE=$'\e[31m' JAUNE=$'\e[33m' GRAS=$'\e[1m' FIN=$'\e[0m'
else
  VERT='' ROUGE='' JAUNE='' GRAS='' FIN=''
fi
info()   { printf '%s\n' "$*"; }
ok()     { printf '%s✔%s %s\n' "$VERT" "$FIN" "$*"; }
erreur() { printf '%s✘ %s%s\n' "$ROUGE" "$*" "$FIN" >&2; }

# Couples « fichier du dépôt » -> « chemin installé, relatif à PREFIX »
fichiers() {
  printf '%s\t%s\n' "vimrc" ".vimrc"
  (cd "$DEPOT" && find vim -type f -name '*.vim' | LC_ALL=C sort) |
    while IFS= read -r f; do
      printf '%s\t%s\n' "$f" ".vim/${f#vim/}"
    done
}

# Refuse les fins de ligne Windows : Vim afficherait des dizaines d'erreurs
verifier_depot() {
  local f
  while IFS=$'\t' read -r f _; do
    if grep -q $'\r' "$DEPOT/$f"; then
      erreur "$f contient des fins de ligne Windows (CRLF)."
      erreur "Corrige avec : sed -i 's/\\r\$//' $f   (ou récupère le dépôt avec git clone)"
      exit 1
    fi
  done < <(fichiers)
}

# Première installation : copie de ce qui existait, une seule fois.
# absents.txt liste les fichiers qui n'existaient pas (à retirer au retour).
sauvegarder() {
  if [ -f "$ORIGINE" ] && [ -d "$(cat "$ORIGINE")" ]; then
    return
  fi
  local dossier src dst
  dossier="$SAUVEGARDES/$(date +%Y-%m-%d_%H-%M-%S)"
  mkdir -p "$dossier"
  : > "$dossier/absents.txt"
  while IFS=$'\t' read -r src dst; do
    if [ -e "$PREFIX/$dst" ] || [ -L "$PREFIX/$dst" ]; then
      mkdir -p "$dossier/$(dirname "$dst")"
      cp -P "$PREFIX/$dst" "$dossier/$dst"
    else
      printf '%s\n' "$dst" >> "$dossier/absents.txt"
    fi
  done < <(fichiers)
  printf '%s\n' "$dossier" > "$ORIGINE"
  ok "Sauvegarde de ta config actuelle : $dossier"
}

installer() {
  local mode="$1" src dst cible n=0 deja=0
  verifier_depot
  mkdir -p "$PREFIX"
  sauvegarder
  while IFS=$'\t' read -r src dst; do
    cible="$PREFIX/$dst"
    mkdir -p "$(dirname "$cible")"
    if [ "$mode" = link ]; then
      if [ -L "$cible" ] && [ "$(readlink "$cible")" = "$DEPOT/$src" ]; then
        deja=$((deja + 1)); continue
      fi
      rm -f "$cible"
      ln -s "$DEPOT/$src" "$cible"
    else
      if [ -f "$cible" ] && [ ! -L "$cible" ] && cmp -s "$DEPOT/$src" "$cible"; then
        deja=$((deja + 1)); continue
      fi
      rm -f "$cible"
      cp "$DEPOT/$src" "$cible"
    fi
    n=$((n + 1))
  done < <(fichiers)
  mkdir -p "$PREFIX/.vim/undodir"
  chmod 700 "$PREFIX/.vim/undodir"
  if [ "$mode" = link ]; then
    ok "$n lien(s) créé(s), $deja déjà en place (un git pull suffit pour mettre à jour)"
  else
    ok "$n fichier(s) copié(s), $deja déjà à jour"
  fi
  info "Rien à relancer : le prochain ${GRAS}vim${FIN} utilise la nouvelle config"
  info "(dans un Vim déjà ouvert : ${GRAS}:source ~/.vimrc${FIN})."
}

# Vim démarre-t-il sans message d'erreur avec un fichier de chaque langage ?
verifier() {
  if ! command -v vim >/dev/null 2>&1; then
    erreur "vim introuvable"
    exit 1
  fi
  if [ ! -f "$PREFIX/.vimrc" ]; then
    erreur "$PREFIX/.vimrc absent : lance d'abord make install"
    exit 1
  fi
  local essai f journal echec=0
  essai="$(mktemp -d)"
  printf 'package main\n\nfunc main() {\n}\n' > "$essai/essai.go"
  printf '#include <unistd.h>\n\nint\tmain(void)\n{\n\treturn (0);\n}\n' > "$essai/essai.c"
  printf 'def f(a, b):\n    return a + b\n' > "$essai/essai.py"
  printf 'all:\n\t@echo ok\n' > "$essai/Makefile"
  for f in essai.go essai.c essai.py Makefile; do
    journal="$essai/$f.log"
    (cd "$essai" && HOME="$PREFIX" vim -N -u "$PREFIX/.vimrc" -i NONE -n -es \
      -c "edit $f" -c 'doautocmd CursorHold' \
      -c "call writefile(split(execute('messages'), \"\\n\"), '$journal')" \
      -c 'qall!' < /dev/null > /dev/null 2>&1) || true
    if [ ! -f "$journal" ]; then
      erreur "$f : Vim n'a pas pu démarrer"
      echec=1
    elif grep -q 'E[0-9]\+:' "$journal"; then
      erreur "$f : erreurs au démarrage"
      grep 'E[0-9]\+:' "$journal" | head -n 10 | sed 's/^/    /' >&2
      echec=1
    else
      ok "$f : Vim démarre sans erreur"
    fi
  done
  rm -rf "$essai"
  return "$echec"
}

desinstaller() {
  local src dst dossier
  if [ ! -f "$ORIGINE" ] || [ ! -d "$(cat "$ORIGINE")" ]; then
    erreur "Aucune sauvegarde trouvée dans $SAUVEGARDES : rien à restaurer"
    exit 1
  fi
  dossier="$(cat "$ORIGINE")"
  while IFS=$'\t' read -r src dst; do
    rm -f "$PREFIX/$dst"
    if [ -e "$dossier/$dst" ] || [ -L "$dossier/$dst" ]; then
      mkdir -p "$(dirname "$PREFIX/$dst")"
      cp -P "$dossier/$dst" "$PREFIX/$dst"
    fi
  done < <(fichiers)
  # dossiers créés par l'installation et restés vides (jamais undodir)
  if [ -d "$PREFIX/.vim" ]; then
    find "$PREFIX/.vim" -mindepth 1 -depth -type d -empty \
      -not -path "$PREFIX/.vim/undodir" -delete 2>/dev/null || true
  fi
  rm -f "$ORIGINE"
  ok "Config d'avant restaurée (copie conservée dans $dossier)"
}

# Outils utilisés par la config : présents ou absents, sans rien installer
dependances() {
  local outil role manque=0
  while IFS='|' read -r outil role; do
    if command -v "$outil" >/dev/null 2>&1; then
      printf '  %s✔%s %-14s %s\n' "$VERT" "$FIN" "$outil" "$role"
    else
      printf '  %s✘%s %-14s %s\n' "$ROUGE" "$FIN" "$outil" "$role"
      manque=$((manque + 1))
    fi
  done <<'LISTE'
vim|obligatoire
git|branche dans la barre d'état, revue de code, signes dans la marge
make|installation, :Build et :Test en C
cc|:Lint, :Build, :Run en C
python3|:Run, :Build, :Test en Python
norminette|:Lint et :Norm en C
c_formatter_42|:Format en C
flake8|:Lint en Python
mypy|:Lint en Python
pytest|:Test en Python (sinon unittest)
go|tout le Go
gofmt|formatage Go
goimports|formatage Go avec les imports
golangci-lint|:Lint en Go
staticcheck|:Lint en Go (si pas de golangci-lint)
gopls|gd, gr et :Rename en Go
rg|find et grep plus rapides
ctags|:Ctags
xclip|copier-coller système (X11, si Vim n'a pas +clipboard)
wl-copy|copier-coller système (Wayland, si Vim n'a pas +clipboard)
LISTE
  if command -v vim >/dev/null 2>&1; then
    if vim --version | grep -q '+clipboard'; then
      printf '  %s✔%s %-14s %s\n' "$VERT" "$FIN" "+clipboard" "Vim accède lui-même au presse-papiers"
    else
      printf '  %s·%s %-14s %s\n' "$JAUNE" "$FIN" "-clipboard" "Vim passe par xclip / wl-copy, sinon OSC 52"
    fi
  fi
  if [ "$manque" -gt 0 ]; then
    info ""
    info "$manque outil(s) absent(s) : les commandes qui les utilisent le signalent"
    info "et continuent sans eux (voir le tableau des dépendances du README)."
  fi
}

case "$ACTION" in
  install)   installer copie ;;
  link)      installer link ;;
  check)     verifier ;;
  uninstall) desinstaller ;;
  deps)      dependances ;;
  *)
    erreur "usage : $0 {install|link|check|uninstall|deps} [PREFIX]"
    exit 2
    ;;
esac
