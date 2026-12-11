#!/usr/bin/env bash
# t2_codigo.sh (equipo): entrega a la instancia las tandas, los addons y el código de los pns_*.
#   t2_codigo.sh tandas <commit|arbol>   copia docs/pendiente/staging a $STG_TRABAJO/tandas
#   t2_codigo.sh addons                  git archive de cada addon «git:» de STG_ADDONS
#   t2_codigo.sh codigo <commit>         git archive de pns_base, pns_ai_mcp y pns_ai_chatboo
# Sin CONFIRMAR=1 solo comprueba y enseña qué copiaría. Con STG_DESTINO=vps copia por scp a
# VPS_DEST (puerto VPS_PORT) y comprueba las huellas allí (decisión 276).
set -euo pipefail
. "$(dirname "$0")/comun.sh"
ACCION=${1:-}
REF=${2:-}
TANDA="STG t2 $ACCION"
EQ="$STG_EQUIPO"

# destino: carpeta local o la del VPS
remoto() {
  if [ "$STG_DESTINO" = vps ]; then ssh -T -p "$VPS_PORT" "$VPS_DEST" "$1"
  else bash -c "$1"; fi
}
destino_dir() {
  if [ "$STG_DESTINO" = vps ]; then echo "$STG_TRABAJO_VPS"; else echo "$STG_TRABAJO"; fi
}
copiar() { # copiar <subcarpeta destino> <archivos...>
  local sub=$1
  shift
  if [ "$STG_DESTINO" = vps ]; then scp -q -P "$VPS_PORT" "$@" "$VPS_DEST:$(destino_dir)/$sub/"
  else cp -p "$@" "$STG_TRABAJO/$sub/"; fi
}
previas() {
  if [ "$STG_DESTINO" = vps ]; then
    [ -n "${VPS_PORT:-}" ] && [ -n "${VPS_DEST:-}" ] || {
      echo "Faltan VPS_PORT y VPS_DEST: read -rp 'Puerto: ' VPS_PORT; read -rp 'Destino: ' VPS_DEST"
      exit 1
    }
  fi
  mkdir -p "$EQ" && chmod 700 "$EQ"
}

tandas() {
  local T S lista
  T=$(mktemp -d "$EQ/tandas.XXXXXX")
  trap "rm -rf -- '$T'" EXIT
  if [ "$REF" = arbol ]; then
    S="$STG_TANDAS_DIR"
    info "origen: árbol de trabajo $S (sin commit; solo ensayo o réplica antes del commit)"
  else
    git -C "$STG_REPO" cat-file -e "$REF^{commit}" 2>/dev/null || { falla "commit $REF"; corte c; }
    git -C "$STG_REPO" archive "$REF" docs/pendiente/staging | tar -x -C "$T"
    S="$T/docs/pendiente/staging"
    info "origen: commit $(git -C "$STG_REPO" rev-parse "$REF")"
  fi
  lista=$(awk '{print $2}' "$S/huellas.txt")
  chk "huellas de los $(printf '%s\n' "$lista" | grep -c .) archivos = huellas.txt" \
    "$(cd "$S" && sha256sum -c --quiet huellas.txt 2>&1 | wc -l | tr -d ' ')" 0
  chk "carpeta tandas en el destino, sin crear" \
    "$(remoto "test -e $(destino_dir)/tandas && echo existe || echo no")" no
  corte "comprobaciones"
  confirmar || { echo "PRUEBA: copiaría $(printf '%s\n' "$lista" | grep -c .) archivos."; return; }
  echo "== [ESCRIBE] tandas en $(destino_dir)/tandas"
  ( cd "$S" && tar -czf "$T/tandas.tar.gz" huellas.txt $lista )
  remoto "umask 077; mkdir -p $(destino_dir)/tandas $(destino_dir)/salidas"
  copiar tandas "$T/tandas.tar.gz"
  chk "extracción y huellas en el destino" "$(remoto "cd $(destino_dir)/tandas && \
    tar -xzf tandas.tar.gz && rm tandas.tar.gz && sha256sum -c --quiet huellas.txt && echo OK")" OK
  cabd "tandas" "$(sha256sum "$S/huellas.txt" | cut -c1-16) (huellas.txt)"
}

addons() {
  local e nombre resto repo commit o h
  for e in $STG_ADDONS; do
    nombre=${e%%=*}
    resto=${e#*=}
    case "$resto" in git:*) ;; *) info "$nombre: carpeta $resto (no se archiva)"; continue ;; esac
    repo=${resto#git:}
    repo=${repo%@*}
    commit=${resto##*@}
    chk "$nombre: commit $(c7 "$commit") en $repo" \
      "$(git -C "$repo" cat-file -t "$commit" 2>&1)" commit
    corte "$nombre"
    chk "$nombre: sin pns_* (decisión 269)" "$(git -C "$repo" ls-tree -r --name-only "$commit" \
      | grep -cE '(^|/)pns_[^/]*/__manifest__\.py$' || true)" 0
    o="$EQ/addons-$nombre-$(c7 "$commit").tar.gz"
    h=$(mktemp -d "$EQ/h.XXXXXX")
    git -C "$repo" archive "$commit" | tar -x -C "$h"
    info "$nombre: $(git -C "$repo" log -1 --format='%h %cs' "$commit"); árbol $(arbol "$h" .)"
    if confirmar; then
      git -C "$repo" archive --format=tar.gz -o "$o" "$commit"
      arbol "$h" . > "$o.huella"
      ( cd "$EQ" && sha256sum "$(basename "$o")" > "$o.sha256" )
      remoto "umask 077; mkdir -p $(destino_dir)/entrega"
      copiar entrega "$o" "$o.huella" "$o.sha256"
      chk "$nombre: huella en el destino" "$(remoto "cd $(destino_dir)/entrega && \
        sha256sum -c --quiet $(basename "$o").sha256 && echo OK")" OK
    fi
    rm -rf -- "$h"
  done
  corte "addons"
  confirmar || echo "PRUEBA: no se ha copiado nada."
}

codigo() {
  local C T o v m hu
  C=$(git -C "$STG_REPO" rev-parse -q --verify "$REF^{commit}" 2>/dev/null || true)
  [ -n "$C" ] || { falla "commit $REF"; corte commit; }
  T=$(mktemp -d "$EQ/codigo.XXXXXX")
  trap "rm -rf -- '$T'" EXIT
  git -C "$STG_REPO" archive "$C" $PNS | tar -x -C "$T"
  v=$(for m in $PNS; do
        printf '%s|installed|%s\n' "$m" "$(grep -oE "'version': *'[^']+'" "$T/$m/__manifest__.py" \
          | grep -oE '[0-9][0-9.]+')"
      done | LC_ALL=C sort | una)
  chk "versiones de los manifiestos ($(c7 "$C"))" "$v" "$STG_VERSIONES"
  hu=$(arbol "$T" $PNS)
  case "$C" in
    "$STG_COMMIT_R17") chk "árbol de R17" "$hu" "$STG_HUELLA_R17"
      chk "marcadores fuera de tests (R17)" "$(marcadores "$T")" 0 ;;
    "$STG_COMMIT_HEAD") chk "árbol del HEAD" "$hu" "$STG_HUELLA_HEAD"
      chk "marcadores fuera de tests (HEAD)" "$(marcadores "$T")" "$STG_MARCADORES_HEAD" ;;
    *) info "commit fuera de stg.env: árbol $hu, marcadores $(marcadores "$T")" ;;
  esac
  corte "código"
  cabd "commit $(c7 "$C")" "$C; árbol $hu"
  confirmar || { echo "PRUEBA: no se ha copiado nada."; return; }
  o="$EQ/pns-$(c7 "$C").tar.gz"
  git -C "$STG_REPO" archive --format=tar.gz -o "$o" "$C" $PNS
  echo "$hu" > "$o.huella"
  echo "$C" > "$o.commit"
  ( cd "$EQ" && sha256sum "$(basename "$o")" > "$o.sha256" )
  echo "== [ESCRIBE] $(basename "$o") en $(destino_dir)/entrega"
  remoto "umask 077; mkdir -p $(destino_dir)/entrega"
  copiar entrega "$o" "$o.huella" "$o.commit" "$o.sha256"
  chk "huella en el destino" "$(remoto "cd $(destino_dir)/entrega && \
    sha256sum -c --quiet $(basename "$o").sha256 && echo OK")" OK
  info "sha256 del .tar.gz: $(cut -d' ' -f1 "$o.sha256")"
}

main() {
  cab "t2 $ACCION $REF"
  previas
  case "$ACCION" in
    tandas) [ -n "$REF" ] || { echo "Uso: t2_codigo.sh tandas <commit|arbol>"; exit 1; }; tandas ;;
    addons) addons ;;
    codigo) [ -n "$REF" ] || { echo "Uso: t2_codigo.sh codigo <commit>"; exit 1; }; codigo ;;
    *) echo "Uso: t2_codigo.sh tandas <commit|arbol> | addons | codigo <commit>"; exit 1 ;;
  esac
  fin "Sigue con la tanda siguiente."
}
mkdir -p "$STG_TRABAJO" && chmod 700 "$STG_TRABAJO"
lanzar "t2-$ACCION"
