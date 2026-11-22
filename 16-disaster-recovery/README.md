# Lab 16 - Аварийное восстановление (Disaster Recovery), PITR и автоматизация тестирования бэкапов

Этот проект посвящён практической отработке сценариев аварийного восстановления (**Disaster Recovery**) для файлов, конфигураций, баз данных и серверов целиком, а также настройке автоматизированного тестирования резервных копий и оформлению **Disaster Recovery Plan (DRP)**.

## 📦 Что выполнено и настроено?
* **Гранулярное восстановление файлов и монтирование архивов:**
  * Отработано точечное восстановление случайно удалённого `/etc/nginx/nginx.conf` из облачного бакета **Yandex Object Storage** (`restic restore --include`) и просмотр зашифрованных снапшотов через FUSE (`restic mount`).
  * Проверено извлечение файлов (`borg extract`) и монтирование локальных репозиториев (`borg mount`).
* **Восстановление базы данных PostgreSQL (Logical & PITR):**
  * Отработано точечное восстановление удалённой таблицы (`DROP TABLE users`) из custom-дампа (`pg_restore --table`).
  * Настроена непрерывная WAL-архивация (`wal_level = replica`, `archive_mode = on`), снят физический бэкап (`pg_basebackup -X fetch`) и выполнен откат базы на конкретную секунду до ошибочного `UPDATE` (**Point-in-Time Recovery**).
* **Реконструкция Linux-сервера (Bare-Metal Recovery):**
  * Отработан сценарий восстановления сервера с нуля: сохранение списка пакетов (`dpkg --get-selections`), развертывание конфигураций и данных сайта из S3 с сохранением прав владельцев (`root`, `www-data`) и валидация конфига (`nginx -t`).
* **Автоматизация тестирования и DRP-документация:**
  * Развёрнут еженедельный скрипт проверки восстановления случайного файла (`test-file-restore.sh` по `cron`) с замером RTO (`restore_test_duration_ms = 6287 ms`) и правилами алертов Prometheus (`RestoreTestFailed`, `NoRecentRestoreTest`).
  * Реализован скрипт проверки целостности дампов БД (`test-db-restore.sh`) и составлен полный документ **[DRP.md](./DRP.md)** с таблицей RPO/RTO, матрицей RACI и чек-листом готовности.

## 🐞 Решенные проблемы (Troubleshooting)

1. **Ошибка `node_textfile_scrape_error 1` и отсутствие метрики `restore_test_success` в Prometheus:**
   * **Причина:** Служба `node_exporter` запускается от отдельного системного пользователя `node_exporter`, а родительская директория `/var/lib/prometheus` имела права `0750` (`drwxr-x---`) с владельцем `prometheus:prometheus`, что блокировало проход к вложенной папке `node-exporter`.
   * **Решение:** Установлены права `0755` на `/var/lib/prometheus` и назначен владелец `node_exporter:node_exporter` для `/var/lib/prometheus/node-exporter` (закреплено в роли Ansible `roles/restic`).

2. **Ошибка `FATAL: requested recovery stop point is before consistent recovery point` при PITR в PostgreSQL:**
   * **Причина:** Физический бэкап `pg_basebackup -Ft` без явного включения журнала транзакций не содержал финальной записи `end-of-backup WAL` внутри архива `base.tar.gz`, из-за чего целевая метка времени оказывалась раньше точки консистентности бэкапа.
   * **Решение:** Использование флага `-X fetch` (`pg_basebackup -D /backup/pg_base -Ft -z -X fetch`), включающего необходимые сегменты WAL непосредственно в базовый бэкап.

## 📸 Визуализация

**Поиск и восстановление удалённого `/etc/nginx/nginx.conf` из облачного репозитория Restic:**
![Restic Find and Restore](images/01-restic-find-deleted-file.png)

**Проверка восстановленного конфига и перезагрузка службы Nginx:**
![Nginx Reload After Restore](images/02-restic-restore-nginx.png)

**Монтирование облачного снапшота Restic как локальной ФС через FUSE:**
![Restic FUSE Mount](images/03-restic-mount-fuse.png)

**Извлечение файлов и монтирование архива BorgBackup:**
![Borg Extract and Mount](images/05-borg-extract-and-mount.png)

**Автоматический еженедельный тест восстановления случайного файла (`cron` + метрики):**
![Automated Restore Test](images/06-automated-restore-test.png)

**Отображение метрики успешного теста восстановления (`restore_test_success = 1`) в Prometheus:**
![Prometheus Restore Metric](images/07-prometheus-restore-metric.png)

**Точечное восстановление удалённой таблицы PostgreSQL из custom-дампа (`pg_restore`):**
![PostgreSQL Table Restore](images/08-pg-restore-table.png)

**Восстановление PostgreSQL на момент времени до ошибочного `UPDATE` (PITR):**
![PostgreSQL PITR Recovery](images/09-pg-pitr-recovery.png)

**Имитация реконструкции сервера (Bare-Metal): список пакетов, восстановление из S3 и тест `nginx -t`:**
![Bare Metal Reconstruction](images/10-bare-metal-reconstruction.png)

**Замер длительности восстановления (RTO в миллисекундах) и экспорт метрики `restore_test_duration_ms`:**
![Restore Duration Metric](images/11-restore-duration-metric.png)

**Автоматическая проверка восстановления дампа PostgreSQL во временную БД (`test-db-restore.sh`):**
![DB Restore Test Script](images/12-db-restore-test-script.png)
