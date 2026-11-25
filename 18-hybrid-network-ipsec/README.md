# Lab 18 - Гибридная инфраструктура и Site-to-Site IPsec VPN (Yandex Cloud + strongSwan)

Этот проект посвящён построению защищённого канала связи **Site-to-Site IPsec VPN (IKEv2)** между облачной инфраструктурой в **Yandex Cloud** (`10.128.0.0/24`) и удалённой офисной площадкой (`192.168.100.0/24`) на базе **strongSwan**, с проверкой шифрования трафика через `tcpdump` и экспортом метрик состояния туннеля для Prometheus.

## 📦 Что выполнено и настроено?
* **Топология гибридной сети:**
  * Облачный шлюз `vpn-cloud` (`ru-central1-a`, приватный IP `10.128.0.10`, статический внешний IP `89.169.137.172`).
  * Офисный шлюз `vpn-office` (`ru-central1-d`, подсеть `office-subnet` `192.168.100.0/24`, приватный IP `192.168.100.10`, статический внешний IP `153.51.175.135`).
  * Настроена группа безопасности `vpn-access` и включена маршрутизация пакетов между интерфейсами (`net.ipv4.ip_forward=1`).
* **Настройка Site-to-Site IPsec (IKEv2 / strongSwan):**
  * Развёрнут `strongSwan` на обеих сторонах с жёсткой криптографией (`ike=aes256-sha256-modp2048!`, `esp=aes256-sha256-modp2048!`) и аутентификацией по PSK (`/etc/ipsec.secrets` с правами `0600`).
  * Учтена особенность облачного NAT 1-to-1: локальная привязка к приватному адресу интерфейса (`left=10.128.0.10` / `192.168.100.10`) при идентификации по публичному статическому IP (`leftid`).
* **Проверка связности, шифрования и мониторинг:**
  * Подтверждена двусторонняя связность между приватными подсетями (`ping` с задержкой ~5 мс и 0% потерь) и работа политик ядра Linux **XFRM** (`ip xfrm policy`).
  * С помощью `tcpdump` на внешнем интерфейсе `eth0` подтверждено, что весь ICMP-трафик инкапсулирован в зашифрованные пакеты **ESP over UDP 4500 (NAT-T)**.
  * Написан скрипт мониторинга состояния туннеля (`scripts/check-vpn-status.sh`) для `node_exporter` textfile collector (`vpn_ipsec_tunnel_up = 1`).

## 🐞 Решенные проблемы (Troubleshooting)

1. **Квоты триального аккаунта по vCPU и SSD в одной зоне доступности (`ru-central1-a`):**
   * **Причина:** На триальном тарифе лимит в одной зоне ограничен 2 vCPU и 10 ГБ `network-ssd`, которые полностью занял первый шлюз `vpn-cloud`.
   * **Решение:** Разнесение шлюзов по двум активным зонам доступности (`ru-central1-a` для облачного шлюза и `ru-central1-d` для офисного шлюза, так как зона `ru-central1-b` выведена из эксплуатации), где у каждой зоны своя независимая квота.

2. **Работа IPsec поверх облачного 1-to-1 NAT в Yandex Cloud:**
   * **Причина:** В облачной ВМ публичный IP не назначен напрямую на сетевую карту `eth0` (там используется приватный IP из VPC), из-за чего указание публичного IP в параметре `left=` мешает демону `charon` привязаться к локальному сокету.
   * **Решение:** Указание приватного IP интерфейса в `left=` при сохранении публичного статического IP в `leftid=` и `right=` — `strongSwan` автоматически активировал режим **NAT Traversal (UDP 4500)**.

## 📸 Визуализация

**Топология развёрнутых VPN-шлюзов в Яндекс.Облаке (`vpn-cloud` и `vpn-office`):**
![VPN VMs Topology](images/01-yc-vpn-vms-topology.png)

**Группа безопасности `vpn-access` и включение маршрутизации (`net.ipv4.ip_forward=1`):**
![Security Group and IP Forward](images/02-yc-sg-and-ip-forward.png)

**Настройка `strongSwan` на облачной стороне (`vpn-cloud`) в режиме ожидания `CONNECTING`:**
![StrongSwan Cloud Config](images/03-strongswan-cloud-config.png)

**Установка защищённого IPsec-туннеля (`ESTABLISHED`, `INSTALLED, TUNNEL`):**
![IPsec Tunnel Established](images/04-ipsec-tunnel-established.png)

**Политики шифрования ядра `ip xfrm policy` и успешный `ping` между приватными сетями:**
![IPsec Ping and XFRM](images/05-ipsec-ping-and-xfrm.png)

**Перехват трафика через `tcpdump`: подтверждение инкапсуляции в зашифрованный `ESP`:**
![Tcpdump Encrypted ESP](images/06-tcpdump-encrypted-esp.png)

**Обратный `ping` из облачной сети (`10.128.0.10`) в офисную (`192.168.100.10`):**
![Reverse Ping from Cloud](images/07-reverse-ping-from-cloud.png)

**Скрипт мониторинга статуса туннеля (`vpn_ipsec_tunnel_up 1`) для Node Exporter:**
![VPN Monitoring Script](images/08-vpn-monitoring-script.png)

**Очистка всех платных облачных ресурсов после завершения лабораторной работы:**
![Cleanup Cloud VPN Resources](images/09-yc-vpn-cleanup.png)
