#!/usr/bin/env bash
# Сборка и выгрузка в Timeweb S3.
# Секреты берутся из окружения или из .env в корне репозитория (файл не коммитится).
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

if [[ -f .env ]]; then
  set -a
  # shellcheck disable=SC1091
  source .env
  set +a
fi

: "${AWS_ACCESS_KEY_ID:?Задайте AWS_ACCESS_KEY_ID}"
: "${AWS_SECRET_ACCESS_KEY:?Задайте AWS_SECRET_ACCESS_KEY}"
: "${S3_BUCKET:?Задайте S3_BUCKET}"
: "${S3_ENDPOINT:?Задайте S3_ENDPOINT}"

export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-ru-1}"
export PATH="${HOME}/.local/share/gem/ruby/3.2.0/bin:${HOME}/.local/bin:${PATH}"

if [[ -x "${root}/vendor/bundle/ruby/"*"/bin/jekyll" ]] || [[ -d vendor/bundle ]]; then
  bundle exec jekyll build
else
  jekyll build
fi

aws_s3() {
  aws s3 "$@" --endpoint-url "${S3_ENDPOINT}" --acl public-read
}

# Полная синхронизация с удалением лишних файлов. Типы для html, шрифтов
# и манифеста задаются отдельными копиями ниже: у aws sync --delete
# нельзя исключать html, иначе он сотрёт их на бакете.
aws_s3 sync _site/ "s3://${S3_BUCKET}/" --delete \
  --cache-control "public, max-age=86400"

# cp, не sync: сразу после первой синхронизации sync считает html неизменённым
# и не обновляет Cache-Control.
aws_s3 cp _site/ "s3://${S3_BUCKET}/" --recursive \
  --exclude "*" --include "*.html" \
  --cache-control "public, max-age=300" \
  --content-type "text/html; charset=utf-8"

aws_s3 cp _site/robots.txt "s3://${S3_BUCKET}/robots.txt" \
  --cache-control "public, max-age=300" \
  --content-type "text/plain; charset=utf-8"

aws_s3 cp _site/sitemap.xml "s3://${S3_BUCKET}/sitemap.xml" \
  --cache-control "public, max-age=300" \
  --content-type "application/xml; charset=utf-8"

if [[ -f _site/site.webmanifest ]]; then
  aws_s3 cp _site/site.webmanifest "s3://${S3_BUCKET}/site.webmanifest" \
    --cache-control "public, max-age=300" \
    --content-type "application/manifest+json; charset=utf-8"
fi

# Шрифты: явный тип, если синхронизация угадала его как octet-stream.
if compgen -G "_site/assets/fonts/*.woff2" > /dev/null; then
  for font in _site/assets/fonts/*.woff2; do
    key="${font#_site/}"
    aws_s3 cp "$font" "s3://${S3_BUCKET}/${key}" \
      --cache-control "public, max-age=2592000" \
      --content-type "font/woff2"
  done
fi

python3 - << 'PY'
import os
from pathlib import Path
endpoint = os.environ["S3_ENDPOINT"].rstrip("/")
bucket = os.environ["S3_BUCKET"]
host = endpoint.split("://", 1)[1]
print(f"https://{bucket}.{host}/")
print(f"https://{bucket}.website.twcstorage.ru/")
PY
