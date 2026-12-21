#!/bin/sh
# Собрать книгу: sh build.sh        все модули
#                sh build.sh 01     только модуль 01
cd "$(dirname "$0")" || exit 1
mkdir -p pdf
TMP=$(mktemp) || exit 1
trap 'rm -f "$TMP"' EXIT
for dir in module-${1:-*}; do
  [ -f "$dir/main.typ" ] || { echo "нет $dir/main.typ"; exit 1; }
  # имя PDF берётся с обложки: #cover("Книга", "Module 01", "Название")
  name=$(sed -n 's/^#cover("\(.*\)", "\(.*\)", "\(.*\)").*/\1 – \2. \3/p' "$dir/main.typ")
  typst compile --root . --format pdf "$dir/main.typ" "$TMP" || exit 1
  cat "$TMP" > "pdf/$name.pdf" || { echo "не удалось записать pdf/$name.pdf: возможно, файл открыт в просмотрщике"; exit 1; }
  echo "готово: pdf/$name.pdf"
done
