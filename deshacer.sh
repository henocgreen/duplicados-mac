#!/bin/zsh
# deshacer.sh — Regresa cada archivo o carpeta a su lugar original.
# Lee el registro.tsv (origen<TAB>destino) que deja la herramienta en la carpeta de cuarentena.
# Uso: zsh deshacer.sh ~/Cuarentena-Mac/NOMBRE-FECHA
#      zsh deshacer.sh ~/Cuarentena-Mac/NOMBRE-FECHA/registro.tsv
# Nunca sobrescribe: si ya hay algo en el lugar original, lo avisa y lo deja como está.

if [[ $1 == -h || $1 == --help || -z $1 ]]; then
  sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0
fi
reg=$1; [[ -d $reg ]] && reg="$reg/registro.tsv"
[[ -f $reg ]] || { echo "No encuentro el registro: $reg"; exit 1; }

ok=0; omitidos=0
while IFS=$'\t' read -r origen destino; do
  [[ -z $origen ]] && continue
  if [[ ! -e $destino ]]; then echo "⚠️  ya no existe: $destino"; (( omitidos++ )); continue; fi
  if [[ -e $origen ]]; then echo "⚠️  ya hay algo en: $origen"; (( omitidos++ )); continue; fi
  if mkdir -p "${origen:h}" && mv -n "$destino" "$origen" && [[ -e $origen ]]; then
    echo "↩︎  ${origen}"; (( ok++ ))
    rmdir "${destino:h}" "${destino:h:h}" 2>/dev/null   # quita carpetas que quedaron vacías
  else
    echo "⚠️  no se pudo regresar: $destino"; (( omitidos++ ))
  fi
done < <(tail -r "$reg" 2>/dev/null || tac "$reg")
echo
echo "Regresados: $ok · Omitidos: $omitidos"
