#!/bin/zsh
# duplicados.sh — Encuentra archivos idénticos (mismo contenido, aunque tengan otro nombre)
# y, si lo pides, mueve las copias extra a ~/Cuarentena-Mac, de donde se pueden regresar.
#
# Uso:
#   zsh duplicados.sh                      Revisa ~/Downloads. Solo muestra, no cambia nada.
#   zsh duplicados.sh ~/Documents          Revisa otra carpeta (incluye subcarpetas).
#   zsh duplicados.sh ~/Downloads --min 10 Solo archivos de 10 MB o más (por defecto 1).
#   zsh duplicados.sh ~/Downloads --aplicar  Mueve las copias extra a cuarentena.
#
# De cada grupo se conserva el archivo con el nombre más corto ("foto.jpg" antes que "foto (1).jpg").
# No toca bibliotecas de Fotos, iMovie, Final Cut, Música ni apps.

setopt NULL_GLOB
TILDE="~"
carpeta=~/Downloads; aplicar=0; min_mb=1
while (( $# )); do
  case $1 in
    --aplicar) aplicar=1 ;;
    --min) shift; min_mb=$1 ;;
    -h|--help) sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "Opción desconocida: $1  (usa --help)"; exit 1 ;;
    *) carpeta=$1 ;;
  esac
  shift
done
[[ $min_mb == <-> ]] || { echo "--min necesita un número de MB"; exit 1; }
[[ -d $carpeta ]] || { echo "No existe la carpeta: $carpeta"; exit 1; }
carpeta=${carpeta:A}

tam() { awk -v b="$1" 'BEGIN { if (b >= 1073741824) printf "%.1f GB", b/1073741824; else printf "%.1f MB", b/1048576 }'; }
zmodload -F zsh/stat b:zstat
tamano() { zstat +size -- "$1" 2>/dev/null; }
corta() { print -r -- "${1/#$HOME/$TILDE}"; }

echo "🔎 Buscando duplicados en $(corta $carpeta) (archivos de ${min_mb} MB o más)…"

# 1) Archivos candidatos, sin paquetes de apps ni bibliotecas.
archivos=("${(@f)$(find "$carpeta" -type f -size +$(( min_mb * 1024 - 1 ))k \
  -not -name '.*' \
  -not -path '*/.*/*' -not -path '*.app/*' -not -path '*.photoslibrary/*' \
  -not -path '*.fcpbundle/*' -not -path '*.imovielibrary/*' -not -path '*.musiclibrary/*' \
  -not -path '*.theater/*' -not -path '*/Cuarentena-Mac/*' 2>/dev/null)}")

# 2) Solo vale la pena comparar los que comparten tamaño.
typeset -A por_tam
for f in $archivos; do [[ -n $f ]] && por_tam[$(tamano "$f")]+="$f"$'\n'; done

# 3) Entre esos, agrupar por huella SHA-1 del contenido.
typeset -A por_huella
for t in ${(k)por_tam}; do
  grupo=("${(@f)${por_tam[$t]%$'\n'}}")
  (( ${#grupo} > 1 )) || continue
  for f in $grupo; do
    h=$(shasum -a 1 "$f" | cut -d' ' -f1)
    por_huella[$h]+="$f"$'\n'
  done
done

grupos=0; extra_bytes=0; extras=()
for h in ${(k)por_huella}; do
  grupo=("${(@f)${por_huella[$h]%$'\n'}}")
  (( ${#grupo} > 1 )) || continue
  # Conservar el de nombre más corto; a igual largo, el de ruta más corta.
  grupo=("${(@f)$(for f in $grupo; do printf '%d\t%d\t%s\n' ${#${f:t}} ${#f} "$f"; done | sort -t$'\t' -k1,1n -k2,2n | cut -f3-)}")
  (( grupos++ ))
  t=$(tamano "${grupo[1]}")
  echo
  echo "  Grupo $grupos · $(tam $t) cada uno"
  echo "    ✅ se queda: $(corta ${grupo[1]})"
  for f in ${grupo[2,-1]}; do
    echo "    ♻️  copia:    $(corta $f)"
    extras+=("$f"); (( extra_bytes += t ))
  done
done

echo
if (( grupos == 0 )); then echo "✨ No encontré duplicados."; exit 0; fi
echo "Grupos de archivos repetidos: $grupos. ${#extras} copias extra que ocupan $(tam $extra_bytes)."

if (( ! aplicar )); then
  echo "Esto fue solo una revisión, no se movió nada."
  echo "Para mover las copias extra a cuarentena: zsh duplicados.sh ${(q-)carpeta} --aplicar"
  exit 0
fi

CUARENTENA="$HOME/Cuarentena-Mac/duplicados-$(date +%Y-%m-%d_%H%M%S)"
mkdir -p "$CUARENTENA" || { echo "No pude crear $CUARENTENA"; exit 1; }
reg="$CUARENTENA/registro.tsv"; : > "$reg"
n=0; movidos=0
for f in $extras; do
  (( n++ ))
  destino="$CUARENTENA/$n-${f:t}"
  if mv -n "$f" "$destino" 2>/dev/null && [[ -e $destino ]]; then
    printf '%s\t%s\n' "$f" "$destino" >> "$reg"; (( movidos++ ))
  else
    echo "  ✗ no se pudo mover: $(corta $f)"
  fi
done
echo
echo "Listo: $movidos copias movidas a $(corta $CUARENTENA)"
echo "• Revisa que todo esté bien y luego arrastra esa carpeta a la Papelera para liberar el espacio."
echo "• Para regresarlas: zsh deshacer.sh \"$CUARENTENA\""
