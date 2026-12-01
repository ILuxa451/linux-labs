# Lab 21 - Шифрование трафика (SSL/TLS), Let's Encrypt, HSTS, CORS и автоматизация HTTPS через Ansible

Финальный проект курса посвящён защите сетевого трафика и веб-приложений: настройке протоколов **TLSv1.2 / TLSv1.3**, выпуску и автоматическому продлению сертификатов **Let's Encrypt (`certbot`)**, усилению безопасности HTTP-заголовков (**HSTS**, **CSP**, **CORS**), а также автоматической проверке сертификатов в **CI/CD** и мониторингу их истечения через **Prometheus / Alertmanager**.

## 🔒 Что выполнено и настроено?
* **Автоматизация HTTPS через Ansible (`ansible/roles/nginx-ssl`):**
  * Разработана полноценная роль `nginx-ssl` для автоматической установки `certbot` и `python3-certbot-nginx`, выпуска сертификатов Let's Encrypt и настройки автопродления по расписанию (`cron`).
  * Создан Jinja2-шаблон конфигурации Nginx (`ssl-site.conf.j2`) с принудительным редиректом HTTP → HTTPS (`301`), современными наборами шифров (`ECDHE` + `AES-GCM` / `CHACHA20-POLY1305`) и отключением устаревших версий протоколов.
* **Продвинутая защита HTTP-заголовков, CORS и Rate Limiting:**
  * Настроен заголовок **HSTS** (`Strict-Transport-Security: max-age=63072000; includeSubDomains; preload`), заголовки **CSP**, `X-Frame-Options`, `X-Content-Type-Options` и политика **CORS** для API-эндпоинтов (включая preflight-запросы `OPTIONS`).
  * Настроено жёсткое ограничение частоты запросов (`limit_req_zone` `5r/m`) для административной панели `/admin/`.
* **CI/CD-валидация и мониторинг срока действия сертификатов:**
  * Подготовлен этап проверки сертификатов и заголовков безопасности в CI/CD (`ci/.gitlab-ci.yml` с использованием `openssl s_client` и `curl`).
  * Настроено правило алертинга Prometheus (`monitoring/ssl_alerts.yml`) по метрике `probe_ssl_earliest_cert_expiry` (от **Blackbox Exporter**) для предупреждения за 7 дней до истечения сертификата.

## 🐞 Решенные проблемы и нюансы (Troubleshooting)

1. **Ограничения публичных API-сканеров для тестовых доменов:**
   * **Причина:** Внешний сервис SSL Labs API отклоняет зарезервированные в RFC домены вроде `example.com` со статусом `"Hostname blacklisted"`.
   * **Решение:** В CI/CD-пайплайне реализована прямая проверка X.509-сертификата через `openssl s_client` и `openssl x509 -noout -dates -checkend`, которая работает автономно для любых внутренних и внешних доменов.

2. **Синтаксис HTTP/2 в современных версиях Nginx:**
   * **Причина:** Директива `listen 443 ssl http2;` в новых версиях Nginx (1.25+) помечена как устаревшая.
   * **Решение:** В тестовой конфигурации использован актуальный синтаксис (`listen 443 ssl;` + отдельная директива `http2 on;`).

## 📸 Визуализация

**Структура роли Ansible `nginx-ssl` и проверка синтаксиса плейбука:**
![Ansible Nginx SSL Role](images/01-ansible-nginx-ssl-role.png)

**Тестирование TLSv1.3, заголовка HSTS, CORS Preflight (`OPTIONS`) и Rate Limiting (`429`) для `/admin/`:**
![SSL HSTS CORS Tests](images/02-ssl-hsts-cors-tests.png)

**Проверка цепочки доверия X.509-сертификата и срока действия через `openssl s_client`:**
![SSL Cert Expiry Check](images/03-ssl-cert-expiry-check.png)
