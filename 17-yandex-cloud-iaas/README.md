# Lab 17 - Облачная инфраструктура IaaS в Yandex Cloud (CLI, Compute, VPC, Disks & Snapshots)

Этот проект посвящён практическому развертыванию и управлению облачной инфраструктурой (**IaaS**) в **Yandex Cloud** с помощью интерфейса командной строки **`yc` CLI**: от настройки каталогов, профилей и сервисных аккаунтов до создания виртуальных машин, изолированных сетей, блочных дисков и резервных снимков (**Snapshots**).

## 📦 Что выполнено и настроено?
* **Управление доступом и CLI (`IAM` & `yc` CLI):**
  * Создан отдельный рабочий каталог `iac-course`, сервисный аккаунт `cli-admin` с ролью `editor` и сгенерирован авторизованный JSON-ключ для автоматизации.
  * Установлен и инициализирован `yc` CLI (`yc init`), настроены профили доступа (`default` и `sa-admin`).
* **Виртуальные машины и сети (`Compute Cloud` & `VPC`):**
  * Развёрнуты облачные ВМ на платформе Intel Ice Lake (`standard-v3`, Ubuntu 22.04 LTS) с подключением по SSH-ключам (`yc-user`).
  * Создана собственная подсеть `my-subnet-a` (`10.2.0.0/24`) в зоне `ru-central1-a` и зарезервирован статический публичный IP-адрес (`51.250.1.20`), привязанный к ВМ через `nat-address`.
* **Хранилище и резервное копирование дисков (`Disks` & `Snapshots`):**
  * Создан дополнительный диск `my-data-disk` (`network-ssd`, 10 ГБ), подключён к ВМ (`attach-disk`), отформатирован в `ext4`, примонтирован в `/data` и прописан в `/etc/fstab` с опцией `nofail`.
  * Снят облачный снимок диска (`my-data-snapshot`) и выполнено восстановление нового тома `restored-disk` из снимка (`--source-snapshot-name`).
* **Деплой приложения и оптимизация затрат (`FinOps`):**
  * На облачном сервере развёрнут веб-сервер **Nginx**, проверена его доступность из интернета (`curl` и браузер), подготовлен скрипт парковки тестовых ВМ (`scripts/manage-dev-vm.sh`) с использованием прерываемых машин (`--preemptible`) и выполнена полная очистка платных ресурсов.

## 🐞 Решенные проблемы (Troubleshooting)

1. **Ошибка квоты `Quota limit vpc.networks.count exceeded` при создании новой VPC:**
   * **Причина:** На триальном аккаунте действует квота максимум на 2 сети VPC на всё облако (по одной сети `default` уже создано в каталогах `default` и `iac-course`).
   * **Решение:** Использована существующая сеть `default` каталога `iac-course`, внутри которой создана новая изолированная подсеть `my-subnet-a` с непересекающимся CIDR `10.2.0.0/24`.

2. **Ошибка валидации `PrimaryV6AddressSpec: Address: invalid ip address` при привязке статического IP:**
   * **Причина:** В актуальной версии `yc` CLI ключ `address=` внутри `--network-interface` задаёт внутренний приватный адрес интерфейса, а не внешний публичный IP.
   * **Решение:** Для привязки зарезервированного внешнего IPv4-адреса использован параметр `nat-address=<STATIC_IP>` совместно с `nat-ip-version=ipv4`.

3. **Ошибка квоты `The limit on total size of network-hdd disks has exceeded` при восстановлении диска из снапшота:**
   * **Причина:** Команда `yc compute disk create` без явного указания типа диска пытается создать том `network-hdd`, лимит которого (20 ГБ) на триальном тарифе уже был исчерпан.
   * **Решение:** Явное указание высокопроизводительного типа диска `--type network-ssd` при создании диска из снимка (`--source-snapshot-name`).

## 📸 Визуализация

**Каталог `iac-course` и сервисный аккаунт `cli-admin` с ролью `editor`:**
![Yandex Cloud Folder and Service Account](images/01-yc-folder-and-sa.png)

**Установка и инициализация `yc` CLI (`yc init`, `folder list`, `config list`):**
![YC CLI Init](images/02-yc-cli-init-and-list.png)

**Создание первой виртуальной машины `my-first-vm-cli` через CLI:**
![Create VM via CLI](images/03-yc-create-vm-cli.png)

**Подключение к облачной ВМ по SSH (`yc-user`) и проверка ресурсов:**
![SSH Connect to Cloud VM](images/04-yc-vm-ssh-connect.png)

**Создание подсети `my-subnet-a` и привязка статического IP (`51.250.1.20`) к ВМ:**
![VPC Subnet and Static IP](images/05-yc-vpc-and-static-ip.png)

**Подключение дополнительного SSD-диска (`/dev/vdb`), форматирование в `ext4` и монтирование в `/data`:**
![Attach and Mount Disk](images/06-yc-attach-and-mount-disk.png)

**Создание снимка диска (`Snapshot`) и восстановление нового диска `restored-disk`:**
![Disk Snapshot and Restore](images/07-yc-disk-snapshot-restore.png)

**Проверка доступности развёрнутого веб-сервера Nginx через `curl`:**
![Nginx Curl Check](images/08-yc-nginx-curl.png)

**Стартовая страница Nginx на публичном статическом IP в браузере:**
![Nginx Browser Check](images/09-yc-nginx-browser.png)

**Очистка всех платных облачных ресурсов после завершения тестов:**
![Cleanup Cloud Resources](images/10-yc-cleanup-resources.png)
