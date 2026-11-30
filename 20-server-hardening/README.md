# Lab 20 - Информационная безопасность, OS Hardening, Ansible Security as Code и сканирование уязвимостей (Lynis, Trivy)

Этот проект посвящён комплексной защите Linux-инфраструктуры по модели **Defence in Depth** (эшелонированная защита) и **Principle of Least Privilege** (принцип наименьших привилегий): от базового аудита ОС, системного аудита и усиления ядра Linux до автоматизации hardening'а через **Ansible**, сканирования уязвимостей (**Lynis**, **Trivy**) и настройки защищённого веб-сервера **Nginx**.

## 🛡️ Что выполнено и настроено?
* **Аудит базовой защиты хоста (OS Hardening):**
  * Проверены настройки SSH (`PermitRootLogin no`, `PasswordAuthentication no`, `PubkeyAuthentication yes`, нестандартный порт, `MaxAuthTries 3`), отсутствие пустых паролей в `/etc/shadow` и разграничение прав в `/etc/sudoers.d/`.
  * Проверена работа сетевого экрана **UFW** с политикой по умолчанию `deny incoming / allow outgoing` и автоматической установки патчей безопасности (**`unattended-upgrades`**).
* **Системный аудит (`auditd`) и усиление ядра (`sysctl`):**
  * Установлен и настроен демон **`auditd`** (`/etc/audit/rules.d/custom.rules`) для отслеживания изменений в `/etc/passwd`, `/etc/shadow`, `/etc/group`, `/etc/sudoers*`, `/etc/ssh/sshd_config` и фиксации всех команд от имени `root` (`ausearch`, `aureport`).
  * Применены параметры сетевой защиты ядра Linux в `/etc/sysctl.d/99-security.conf` (`rp_filter = 1`, `tcp_syncookies = 1`, отключение ICMP-редиректов и маршрутизации пакетов).
* **Security as Code (Автоматизация через Ansible):**
  * Разработаны роли **`ansible/roles/common-hardening`**, **`ansible/roles/nginx`** и **`ansible/roles/security-scan`** с Jinja2-шаблонами (`sshd_config.j2`, `sudoers.j2`, `50unattended-upgrades.j2`, `audit.rules.j2`, `99-security.conf.j2`, `site.conf.j2`), проверенные в режиме `--check --diff`.
  * Подготовлен шаблон регулярного DevSecOps-пайплайна (`ci/.gitlab-ci.yml`) для блокировки уязвимых образов в CI и еженедельного аудита серверов по расписанию с отправкой алертов в **Alertmanager**.
* **Сканирование уязвимостей и Hardened Nginx:**
  * Выполнен аудит безопасности хоста с помощью **`Lynis`** (`lynis audit system`) с расчётом **Hardening Index** и статический анализ зависимостей/образов через **`Trivy`** (`trivy image`, `trivy fs`).
  * Развёрнут и протестирован эталонный защищённый **Nginx** с HTTPS (`TLSv1.2`/`TLSv1.3`), скрытием версии (`server_tokens off`), security-заголовками (`X-Frame-Options`, `X-Content-Type-Options`, `CSP`, `Referrer-Policy`), блокировкой скрытых файлов (`location ~ /\.`) и защитой от флуда (`limit_req` -> HTTP `429`).

## 🐞 Решенные проблемы и нюансы безопасности (Troubleshooting & OPSEC)

1. **Защита от переполнения диска логами `auditd`:**
   * **Причина:** Правило аудита чтения лога аутентификации (`-w /var/log/auth.log -p r`) вызывает каскадное логирование при обращении системных служб (`rsyslog`, `journald`).
   * **Решение:** Исключено правило мониторинга чтения `auth.log` в пользу целевого аудита изменений критичных конфигурационных файлов и системных вызовов `execve` с `euid=0`.

2. **Соблюдение принципов OPSEC при публикации отчётов:**
   * **Причина:** Публикация полных конфигураций безопасности продакшн-серверов в открытых репозиториях раскрывает поверхность атаки.
   * **Решение:** Все конфигурационные шаблоны в репозитории параметризованы через переменные Ansible (`defaults/main.yml`), а проверка изменений выполнялась в безопасном режиме `ansible-playbook --check --diff`.

## 📸 Визуализация

**Аудит параметров SSH, отсутствия пустых паролей и правил `sudoers`:**
![SSH and Sudo Audit](images/01-ssh-and-sudo-audit.png)

**Настройка системного аудита `auditd` (`aureport`) и сетевых параметров ядра (`sysctl`):**
![Auditd and Sysctl Hardening](images/02-auditd-and-sysctl-hardening.png)

**Структура роли Ansible `common-hardening` (Security as Code):**
![Ansible Hardening Role Structure](images/03-ansible-hardening-role-structure.png)

**Безопасный пробный прогон плейбука hardening'а (`ansible-playbook --check --diff`):**
![Ansible Hardening Dry Run](images/04-ansible-hardening-dry-run.png)

**Аудит безопасности Linux-сервера с помощью `Lynis` и расчёт Hardening Index:**
![Lynis Security Audit](images/05-lynis-security-audit.png)

**Сканирование зависимостей и Docker-образов на CVE-уязвимости с помощью `Trivy`:**
![Trivy Container Scan](images/06-trivy-container-scan.png)

**Тестирование защищённого Nginx (Security Headers, скрытие версии, запрет скрытых файлов и Rate Limiting 429):**
![Hardened Nginx Tests](images/07-hardened-nginx-tests.png)
