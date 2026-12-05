# Сайт Ютта Александра Владимировича

Статический сайт на Jekyll: портфолио хирурга, онколога и колопроктолога.

## Править мета для SEO

Все заголовки, описания, ключевые слова, robots, Open Graph и коды верификации собраны в [`_data/meta.yml`](_data/meta.yml). Ключ страницы совпадает с `meta_id` во front matter.

Канонический адрес — поле `url` в [`_config.yml`](_config.yml). От него зависят canonical, sitemap и директива Host для Яндекса. Когда появится свой домен, достаточно заменить эту строку и пересобрать сайт.

Телефон, адрес, часы и образование — в [`_data/doctor.yml`](_data/doctor.yml). Списки услуг — в [`_data/services.yml`](_data/services.yml). Вопросы и ответы — в [`_data/faq.yml`](_data/faq.yml): в текстах работают подстановки `{phone}`, `{email}`, `{address}`, `{hours}`, `{clinic}`, `{metro}`.

Пустые `yandex_verification`, `google_site_verification`, `yandex_metrika` и `google_analytics` не выводят код. Номер счётчика Метрики — только цифры, идентификатор GA4 — целиком, вида `G-XXXXXXXX`.

## Сборка

```bash
bundle install
bundle exec jekyll build
bundle exec jekyll serve
```

Готовые файлы появляются в `_site/`.

## Публикация

Секреты хранятся в `.env` (образец — `.env.example`), не в репозитории.

```bash
./bin/deploy.sh
```

Сайт открывается по адресу `https://554067b2-site-utt.website.twcstorage.ru/`. Индексный файл — `index.html`.

Технический хост `website.twcstorage.ru` отдаёт заголовок `X-Robots-Tag: noindex`. Поисковики не проиндексируют этот адрес, даже если в мета стоит `index`. Для индексации нужен свой домен: его прописывают одной строкой в `url` внутри `_config.yml` и пересобирают сайт.

Несуществующий адрес на самом бакете отвечает 403, а не страницей `404.html`: хранилище не отдаёт код 404 на отсутствующий ключ.

## Домен

`доктор-ютт.рф` смотрит на бакет через свой образ в [`proxy/`](proxy/). Ingress в [`k8s/site.yaml`](k8s/site.yaml) только принимает домен и отдаёт трафик этому поду.

```bash
docker build -t ghcr.io/harius84/site-utt-proxy:latest proxy
docker push ghcr.io/harius84/site-utt-proxy:latest
kubectl apply -f k8s/site.yaml
```

Пуш в `main` с изменениями в `proxy/` собирает и публикует тот же тег сам. Пакет в GHCR должен быть публичным, иначе кластеру нужен `imagePullSecret`.

Прокси кэширует ответы 200, 301 и 302 на час внутри пода. Коды 400, 401, 403, 404, 405, 410 и 414 подменяются страницей `/404.html` с кодом 404: у бакета отсутствующий ключ — это 403. Заголовок `X-Robots-Tag: noindex` технического хоста до посетителя не доходит.

Класс Ingress — `nginx`. DNS внутри образа — `kube-dns.kube-system.svc.cluster.local`; если в кластере другое имя, его меняют в `proxy/nginx.conf` и образ пересобирают.

Когда на домене будет HTTPS, пропишите `https://доктор-ютт.рф` в `url` внутри `_config.yml` и заново опубликуйте сайт. Пока там технический хост, canonical и sitemap указывают на него.
