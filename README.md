# Linux Labs

Практические лабораторные по администрированию Linux.
Стек: Ubuntu Server 22.04, VirtualBox, netplan, systemd, UFW, OpenSSH.

## Использование
Репозиторий носит учебный характер. Все конфиги обезличены,
приватные ключи и пароли не хранятся.

## Цель
Систематизировать практические навыки и документировать решения
реальных проблем, с которыми сталкиваюсь при настройке.

## 🏁 Статус проекта
✅ **Блок Linux-администрирования и DevOps-инфраструктуры полностью завершён.**

Выполнена **21 практическая лабораторная работа** по следующим направлениям:
* **Базовое администрирование Linux:** управление пользователями и правами (`sudoers`), дисками и файловыми системами (`LVM`, `NFS`, `Samba`), службами (`systemd`), сетевыми сервисами (`Nginx`, `Reverse Proxy`, `DNS/DHCP`) и баш-скриптингом.
* **Автоматизация и IaC:** управление конфигурациями с помощью **Ansible** (инвентари, плейбуки, роли, шаблоны `Jinja2`, шифрование секретов `Ansible Vault`).
* **Наблюдаемость и алертинг (Observability):** сбор метрик и логов с помощью **Prometheus**, **Node Exporter**, **Blackbox Exporter**, **VictoriaMetrics**, **ELK Stack (Elasticsearch, Logstash, Kibana)**, визуализация в **Grafana** и маршрутизация уведомлений через **Alertmanager** (включая интеграцию с Telegram).
* **Надёжность, БД и резервное копирование:** администрирование **PostgreSQL** (`WAL`, `PITR`), инкрементальные и дедуплицированные бэкапы (**BorgBackup**, **Restic**) с выгрузкой в объектное хранилище **S3** (Yandex Object Storage) по политике **GFS**.
* **Облака и контейнеризация:** работа в **Yandex Cloud** (`VPC`, `NAT-шлюз`, `Preemptible VM`, `Container Registry`), гибридные сети (**Site-to-Site IPsec VPN**), упаковка приложений в **Docker** (`Dockerfile`) и оркестрация в **Kubernetes** (`Deployment`, `Service`, масштабирование, `Rolling Update` и `Rollback`).
* **Информационная безопасность (Hardening & DevSecOps):** усиление защиты ОС (`SSH`, `UFW`, `unattended-upgrades`, `auditd`, `sysctl`), сканирование уязвимостей (**Lynis**, **Trivy**), автоматизация `Security as Code` через Ansible и настройка **HTTPS (`TLSv1.2/1.3`, Let's Encrypt, HSTS, CORS, Rate Limiting)**

## Лабораторные

### [Lab 01 — Базовая настройка сервера](./01-server-basics/)
- Статический IP через Netplan
- Hostname (FQDN), NTP
- UFW с минимально необходимыми правилами
- Hardening SSH (порт, отключение root/паролей, ключи Ed25519)

**Разобранные проблемы:** [troubleshooting](./01-server-basics/troubleshooting.md)
- `Network is unreachable` — неверный шлюз в netplan
- `Connection refused` на SSH
- DHCP после reboot — конфликт netplan ↔ cloud-init ↔ subiquity
- Зависание `ssh -T` при нескольких ключах
- Дублирование параметров в sshd_config

### [Lab 02 — systemd: службы и таймеры](./02-systemd/)
- Bash-скрипт резервного копирования с обработкой ошибок и логированием
- Системный пользователь `backup-user` без shell (принцип минимальных привилегий)
- `my-backup.service` типа `oneshot` с директивами безопасности
  (`NoNewPrivileges`, `PrivateTmp`, `ReadWritePaths`)
- `my-backup.timer` — ежедневный запуск с `Persistent=true`
- Проверена персистентность после reboot

### [Lab 03 — systemd: Socket Activation](#lab-03--systemd-socket-activation)

*   Реализация легковесного HTTP-сервера на Bash/awk
*   Шаблонный юнит `.service` (`Accept=yes`) с изоляцией от `hello-user`
*   Юнит `.socket` для запуска службы только при входящем запросе
*   Настройка `StandardInput/Output=socket` и отладка ошибок передачи дескрипторов

**Разобранные проблемы:** [troubleshooting](#troubleshooting)

*   Ошибка `126` из-за ограничений `ProtectHome`
*   Ошибка `Got no socket` при сокет-активации
*   Исправление ответа `HTTP/0.9` через корректные заголовки в `awk`

### [Lab 04 — FreeIPA: Развертывание Linux-домена](./04-freeipa-domain/)

*   Развертывание FreeIPA в Docker (LDAP, Kerberos, DNS, CA).
*   Настройка статического IP, FQDN и освобождение порта 53 (DNS).
*   Автоматизация установки через `--unattended` с параметрами домена.
*   Диагностика и ручной запуск служб (`dirsrv`, `krb5kdc`, `httpd`).

**Разобранные проблемы:** [troubleshooting](./04-freeipa-domain/)

*   Конфликт cgroups v2 (`--skip-mem-check`).
*   Конфликт с системным `systemd-resolved`.
*   Ошибка `ipa-client-install` в Docker и правка `resolv.conf`.

### [Lab 05 — Файловый сервер Linux: NFS и Samba](./05-nfs-samba/)

*   Развертывание NFS-сервера для Linux-клиентов (экспорт каталогов, `root_squash`).
*   Установка и настройка Samba с интеграцией в домен Active Directory (`realm join`, `net ads join`).
*   Проверка доменной аутентификации через `wbinfo` и `getent`.
*   Монтирование Windows-шары с Linux-клиента через CIFS (`cifs-utils`).

**Разобранные проблемы:** [troubleshooting](./05-nfs-samba/)

*   Проблемы с DNS (`Temporary failure in name resolution`) и Kerberos (кириллическое имя администратора).
*   Конфликт `sssd` и `winbind` при вводе в домен.
*   Известная проблема совместимости Windows 11 24H2 и Samba 4.15 (ошибка 67 при подключении к SMB-шаре).
*   Баг Samba 4.15: Нестабильная работа `winbind` после пересоздания keytab (службы временно отключены для стабильности сервера).

### [Lab 06 — Git для инфраструктуры (IaC)](./06-git-infra/)

*   Создание структуры инфраструктурного репозитория (best practices).
*   Настройка `.gitignore` для защиты секретов (ключи, сертификаты, пароли).
*   Работа с историей: откат коммитов (`git revert`), ветвление (`hotfix`), слияние (`merge`).
*   Продвинутые практики: `git stash`, поиск по истории (`git blame`, `git log -S`).
*   Настройка `pre-commit` хука для автоматической проверки Bash-скриптов через `shellcheck`.

**Разобранные проблемы:** [troubleshooting](./06-git-infra/)

*   Проблема с путями при создании Git-хуков в подпапке (решение через абсолютные пути).
### [Lab 07 — Автоматизация с Ansible](./07-ansible/)

*   Установка и настройка Ansible (Control Node + Managed Node).
*   Настройка SSH-доступа без пароля (`ssh-copy-id`).
*   Создание Inventory (`inventory.ini`) и проверка связи (`ansible -m ping`).
*   Выполнение ad-hoc команд (управление пакетами, копирование файлов).
*   Написание Playbook: `bootstrap.yml` (базовые настройки) и `deploy_nginx.yml` (установка Nginx + кастомная страница с Jinja2 + Handlers).

**Разобранные проблемы:** [troubleshooting](./07-ansible/)

*   Ошибка `Missing sudo password` (решено настройкой NOPASSWD в sudoers на клиенте).
*   Ошибка `Permission denied (publickey)` при запуске Ansible через `sudo` (решено запуском от имени обычного пользователя).

### [Lab 08 — Продвинутый Ansible (Templates, Vars, Handlers)](./08-ansible-advanced/)

*   Структурирование переменных (`group_vars`, `host_vars`).
*   Использование Jinja2-шаблонов для генерации конфигов Nginx.
*   Циклы (`loop`) и условные операторы (`when`, `if`).
*   Хендлеры для перезагрузки служб при изменении конфигов.
*   Генерация самоподписанных SSL-сертификатов.

**Разобранные проблемы:** [troubleshooting](./08-ansible-advanced/)

*   Решение ошибок `item is undefined` и `undefined variable` при использовании циклов и условий.
*   Настройка прав доступа к SSL-ключам для Nginx.

### [Lab 09 — Ansible Roles: Продвинутая оркестрация (PostgreSQL + Django)](./09-ansible-roles/)

*   Создание переиспользуемых ролей (`postgresql`, `django_app`) через `ansible-galaxy init`.
*   Разделение логики по файлам (`tasks`, `defaults`, `handlers`, `templates`, `vars`).
*   Написание шаблона конфига `postgresql.conf.j2`.
*   **Связывание ролей:** Главный плейбук `site.yml` оркестрирует работу обеих ролей.
*   **Разделение хостов (теги):** Логическое разделение на `dbservers` и `appservers` в `site.yml` с использованием тегов (`--tags database`, `--tags application`).
*   **Передача данных через Facts:** Получение IP-адреса БД через `ansible_default_ipv4` и передача его в роль приложения через `hostvars` и `set_fact`.
*   **Управление секретами (Ansible Vault):** Шифрование паролей БД в `group_vars/prod/vault.yml` и запуск плейбука с `--ask-vault-pass`.
*   **CI/CD и Molecule:** Настройка `yamllint`, `ansible-lint` и GitHub Actions (`.github/workflows/ci.yml`). Инициализация тестового сценария в Molecule.
*   **Идемпотентность:** Настройка тасков (создание маркер-файлов) для обеспечения `changed=0` при повторных запусках.

**Разобранные проблемы:** [troubleshooting](./09-ansible-roles/)

*   Решение конфликтов YAML при инициализации роли.
*   Адаптация под версию PostgreSQL в Ubuntu 20.04 (откат с 14 на 12).
*   Отладка прав доступа (`become`) и NOPASSWD в sudoers.
*   Ошибка `undefined variable 'db_host_ip'` при запуске с тегами (решено через `tags: always`).
*   Разрешение подключения к БД по внешнему IP в `pg_hba.conf`.
*   Исправление неидемпотентного запуска миграций Django (использование `creates`).

### [Lab 10 — Ansible: Мониторинг (Prometheus)](./10-ansible-monitoring/)

*   Создание роли Ansible для установки Prometheus из бинарников (в обход apt).
*   Настройка Node Exporter для сбора системных метрик (CPU, RAM, Диски).
*   Генерация конфигурации Prometheus через шаблоны Jinja2.
*   Работа с Pull-моделью сбора метрик.

**Разобранные проблемы:** [troubleshooting](./10-ansible-monitoring/)

*   Ошибка `when` is not a valid attribute for a Play (исправление логики плейбука).
*   Отсутствие файла `Debian.yml` при вызове `include_vars`.
*   Блокировка порта 9090 файрволом UFW.
*   Проблема с `sudo` при локальном запуске Ansible.

### [Lab 11 — Ansible: Визуализация (Grafana)](./11-ansible-monitoring/)

*   Создание роли Ansible для установки Grafana из бинарников.
*   Настройка автоматического подключения к Prometheus через Provisioning.
*   Автоматическая загрузка готовых дашбордов с grafana.com (ID 1860).
*   Создание собственных панелей визуализации (PromQL).

**Разобранные проблемы:** [troubleshooting](./11-ansible-monitoring/)

*   Отсутствие файла `Debian.yml` при вызове `include_vars`.
*   Блокировка порта 3000 файрволом UFW.
*   Ошибка парсинга YAML (DataSource provisioning error) в Grafana.
*   Проблема с именованием папок при создании симлинков (grafana-v10.4.2).

### [Lab 12 — Ansible: Централизованное логирование (ELK Stack)](./12-ansible-elk/)

*   Создание ролей Ansible для развертывания Elasticsearch, Kibana и Filebeat.
*   Настройка системных параметров (`vm.max_map_count`) для работы Elasticsearch.
*   Обход блокировки официальных репозиториев Elastic (использование зеркала Яндекса).
*   Поиск по логам в Kibana с помощью языка KQL.

**Разобранные проблемы:** [troubleshooting](./12-ansible-elk/)

*   Ошибка `403 Forbidden` при скачивании Elasticsearch/Filebeat (решено использованием зеркала Яндекса).
*   Ошибка `node settings must not contain any index level settings` (удалены устаревшие настройки из конфига).
*   Ошибка `Unknown configuration key(s): "kibana.index"` (параметр удален в Kibana 8.x).
*   Падение службы Kibana из-за ошибки `xpack.security.enabled` (параметр удален из конфига).

### [Lab 13 — Ansible: Настройка уведомлений и алертинга (Alertmanager)](./13-ansible-alertmanager/)

*   Создание роли Ansible для установки и настройки Prometheus Alertmanager.
*   Настройка двухканальной доставки уведомлений (`critical-group`): Telegram (для мгновенного реагирования) и Email через SMTP Яндекса (для отчётности).
*   Настройка правил ингибирования (`inhibit_rules`) и окон тишины (`Silence`) на время регламентных работ.
*   Проверка полного цикла инцидента: имитация падения `node_exporter` (`FIRING`) и последующее восстановление (`RESOLVED`).

**Разобранные проблемы:** [troubleshooting](./13-ansible-alertmanager/)

*   Таймаут подключения к `api.telegram.org` с виртуальной машины из-за блокировок провайдера (решено поднятием HTTP-прокси `tinyproxy` на хост-машине с VPN и настройкой `http_config.proxy_url`).
*   Ошибка `cannot unmarshal !!str into int64` при запуске Alertmanager (решено приведением `chat_id` к числу через фильтр `| int` в шаблоне Jinja2).
*   Ошибка `telebot: invalid character '<' looking for beginning of value` (решено удалением дублирующего параметра `api_url` внутри секции `telegram_configs`).
*   Ошибка `sudo: a password is required` при запуске плейбука (решено использованием флага `--ask-become-pass`).

### [Lab 14 — Ansible: Резервное копирование и восстановление (BorgBackup, Restic S3, Windows Backup)](./14-ansible-backup/)

*   Создание ролей Ansible для автоматизации резервного копирования с помощью BorgBackup (`borgmatic`) и Restic (в S3-хранилище).
*   Настройка политики хранения GFS (`7 daily / 4 weekly / 6 monthly`), блочной дедупликации и клиентского шифрования.
*   Интеграция статуса бэкапов с Prometheus (`textfile collector`) и настройка алертинга `BackupFailed` в Telegram и Email.
*   Практика резервного копирования и восстановления файлов на Windows Server (`wbadmin`).

**Разобранные проблемы:** [troubleshooting](./14-ansible-backup/)

*   Несрабатывание перенаправления вывода `>` в хуке `after_backup` в `borgmatic` (решено оборачиванием команды в `sh -c` и добавлением `force: no` в Ansible).
*   Ошибка `403 Forbidden` при скачивании бинарников MinIO (решено развертыванием локального S3-эмулятора на порту `9000`).
*   Ограничение `wbadmin` на сохранение бэкапа на системный том `C:` (решено подключением виртуального диска VHDX).

### [Lab 15 — Облачное объектное хранилище S3 и резервное копирование в Yandex Cloud (AWS CLI, Restic, Ansible)](./15-yandex-cloud-s3/)

*   Настройка облачной инфраструктуры в Yandex Cloud: создание сервисного аккаунта (`backup-sa` с ролью `storage.editor`), выпуск статических ключей доступа (защита через Ansible Vault) и создание приватного бакета в Object Storage.
*   Управление объектами и настройка политики жизненного цикла (`lifecycle.json`: переходы `STANDARD` → `COLD` → `ICE` и удаление через 365 дней) с помощью AWS CLI и Ansible.
*   Автоматизация шифрованного резервного копирования (`/etc`, `/home`) в S3-хранилище через Restic с политикой хранения GFS и выгрузкой метрик статуса бэкапа в Prometheus (`node_exporter` textfile collector).

**Разобранные проблемы:** [troubleshooting](./15-yandex-cloud-s3/)

*   Игнорирование `endpoint_url` из `~/.aws/config` в версии `aws-cli 1.22` (решено явной передачей `--endpoint-url https://yandexcloud.net`).
*   Ошибка валидации `Unknown parameter "Id"` при применении `lifecycle.json` в `botocore` (решено исправлением регистра ключа на `"ID"`).
*   Ошибка `Permission denied` при чтении файла метрик `restic.prom` пользователем `prometheus` (решено добавлением `chmod 0644` в скрипт бэкапа).

### [Lab 16 — Аварийное восстановление (Disaster Recovery), PITR и тестирование бэкапов](./16-disaster-recovery/)

*   Практическая отработка гранулярного восстановления конфигураций из облачного S3 (`restic restore`, `restic mount`) и локального репозитория (`borg extract`, `borg mount`).
*   Восстановление баз данных PostgreSQL: точечное восстановление удалённой таблицы (`pg_restore --table`) и физическое восстановление на момент времени до ошибочного запроса (**PITR** с использованием `pg_basebackup -X fetch` и WAL-архивации).
*   Моделирование реконструкции Linux-сервера с нуля (`dpkg --get-selections` + восстановление конфигураций и данных из облака) и автоматизация еженедельного тестирования бэкапов с экспортом RTO-метрик в Prometheus.
*   Разработка полного **[Плана аварийного восстановления (DRP.md)](./16-disaster-recovery/DRP.md)** с таблицей RPO/RTO, матрицей ответственности RACI и чек-листом готовности.

**Разобранные проблемы:** [troubleshooting](./16-disaster-recovery/)

*   Ошибка `node_textfile_scrape_error 1` из-за прав `0750` на родительскую директорию `/var/lib/prometheus` (решено открытием прав на проход `0755` и назначением владельца `node_exporter`).
*   Ошибка консистентности при откате PostgreSQL PITR (`requested recovery stop point is before consistent recovery point`) — решено добавлением флага `-X fetch` при создании базового бэкапа.

### [Lab 17 — Облачная инфраструктура IaaS в Yandex Cloud (CLI, Compute, VPC, Snapshots)](./17-yandex-cloud-iaas/)

*   Настройка каталогов, профилей доступа и сервисных аккаунтов в **Yandex Cloud** с помощью **`yc` CLI**.
*   Развертывание виртуальных машин (`standard-v3`, Ubuntu 22.04 LTS), настройка подсетей **VPC**, резервирование статических публичных IP-адресов и публикация веб-сервера **Nginx**.
*   Управление блочными дисками (`attach-disk`, `ext4`, `/etc/fstab`), создание облачных снимков (**Snapshots**) и восстановление дисков из снапшотов, а также оптимизация расходов (**Preemptible VM** и парковка по расписанию).

**Разобранные проблемы:** [troubleshooting](./17-yandex-cloud-iaas/)

*   Квота триального аккаунта `vpc.networks.count` (решено созданием новой подсети `10.2.0.0/24` внутри существующей сети `default`).
*   Ошибки валидации `nat-address` при привязке внешнего IP и квоты `network-hdd` при восстановлении снапшота (решено явным указанием `--type network-ssd`).

### [Lab 18 — Гибридная инфраструктура и Site-to-Site IPsec VPN (Yandex Cloud + strongSwan)](./18-hybrid-network-ipsec/)

*   Построение защищённого туннеля **Site-to-Site IPsec (IKEv2)** между облачной сетью (`10.128.0.0/24`) и офисной подсетью (`192.168.100.0/24`) с использованием **strongSwan** и пре-шаред ключей (PSK).
*   Настройка маршрутизации ядра (`ip_forward`, политики **XFRM**), диагностика шифрованного трафика (`ESP over UDP 4500` через `tcpdump`) и экспорт метрики `vpn_ipsec_tunnel_up` для Prometheus.

**Разобранные проблемы:** [troubleshooting](./18-hybrid-network-ipsec/)

*   Распределение шлюзов по разным зонам доступности (`ru-central1-a` и `ru-central1-d`) для обхода триальных квот по vCPU/SSD и учёта недоступности `ru-central1-b`.
*   Настройка `left` vs `leftid` в `strongSwan` для корректной работы **NAT-T (UDP 4500)** поверх облачного 1-to-1 NAT.

### [Lab 19 — Контейнеризация (Docker), Yandex Container Registry и оркестрация в Kubernetes](./19-docker-containers/)

*   Установка **Docker Engine**, настройка зеркал реестров (`daemon.json`), сборка собственных образов из **`Dockerfile`** (Python/Flask) и публикация в **Yandex Container Registry** (`cr.yandex`).
*   Развёртывание приложений в **Kubernetes** (`Deployment`, `Service`), горизонтальное масштабирование (`kubectl scale`), обновления без простоя (**Rolling Update**) и откаты (**Rollback**).

**Разобранные проблемы:** [troubleshooting](./19-docker-containers/)

*   Настройка `registry-mirrors` в `/etc/docker/daemon.json` для обхода сетевых таймаутов `auth.docker.io`.
*   Обход триальных дисковых квот Yandex Managed Kubernetes (`>= 30 ГБ` на ноду) через развёртывание локального кластера **Kubernetes (`kind`)** с загрузкой образов `kind load docker-image`.

### [Lab 20 — Информационная безопасность, OS Hardening, Ansible Security as Code и сканирование уязвимостей (Lynis, Trivy)](./20-server-hardening/)

*   Реализация модели **Defence in Depth** и **Principle of Least Privilege**: аудит **SSH**, **UFW**, **`unattended-upgrades`**, настройка системного аудита **`auditd`** и сетевых параметров ядра **`sysctl`**.
*   Разработка ролей Ansible **`common-hardening`**, **`nginx`** и **`security-scan`** (Security as Code), сканирование хостов (**`Lynis`**) и контейнеров (**`Trivy`**) на уязвимости **CVE**, настройка защищённого веб-сервера **Nginx** (`TLS 1.2/1.3`, security headers, `rate limiting`).

**Разобранные проблемы:** [troubleshooting](./20-server-hardening/)

*   Оптимизация правил `auditd` для предотвращения каскадной записи логов при чтении `/var/log/auth.log`.
*   Параметризация конфигураций безопасности и соблюдение практик **OPSEC** при ведении публичной документации.

### [Lab 21 — Шифрование трафика (SSL/TLS), Let's Encrypt, HSTS, CORS и автоматизация HTTPS через Ansible](./21-ssl-tls-encryption/)

*   Разработка роли Ansible **`nginx-ssl`** для выпуска и автопродления сертификатов **Let's Encrypt (`certbot`)**, настройки **TLSv1.2/TLSv1.3**, заголовков **HSTS**, **CSP**, **CORS** и защиты `/admin/` через **Rate Limiting**.
*   Интеграция проверки сертификатов (`openssl s_client`) в **CI/CD** и мониторинга истечения срока их действия (`probe_ssl_earliest_cert_expiry`) в **Prometheus / Alertmanager**.

**Разобранные проблемы:** [troubleshooting](./21-ssl-tls-encryption/)

*   Замена внешнего вызова SSL Labs API в CI/CD на автономную проверку срока действия сертификатов через `openssl x509 -checkend`.
*   Адаптация директивы `http2 on;` под актуальные версии Nginx 1.25+.
