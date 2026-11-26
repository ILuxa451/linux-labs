# Lab 19 - Контейнеризация (Docker), Yandex Container Registry и оркестрация в Kubernetes

Этот проект охватывает полный жизненный цикл контейнеризированного приложения: от запуска готовых образов (`Nginx`) и упаковки собственного веб-приложения на **Python / Flask** в **Docker-образ** (`Dockerfile`) до публикации в облачный реестр **Yandex Container Registry** и оркестрации в **Kubernetes** (масштабирование реплик, обновления без простоя **Rolling Update** и откат **Rollback**).

## 📦 Что выполнено и настроено?
* **Docker Engine и запуск контейнеров:**
  * На облачной ВМ `docker-host` (Ubuntu 22.04) установлен Docker, настроены права без `sudo` (`usermod -aG docker`) и зеркала реестров (`/etc/docker/daemon.json`).
  * Запущен контейнер `my-nginx` с пробросом портов (`-p 80:80`), проверены логи (`docker logs`) и внутреннее окружение (`docker exec`).
* **Сборка собственного образа (`Dockerfile`):**
  * Разработано веб-приложение на Python/Flask (`app/app.py`, `app/requirements.txt`), написан `Dockerfile` на базе `python:3.11-slim`.
  * Собран образ `my-flask-app`, протестирован запуск нескольких экземпляров на разных портах (`5000` и `8080`) с передачей переменных окружения (`-e PORT=8080`).
* **Облачный реестр (`Yandex Container Registry`):**
  * Создан реестр `my-registry` (`cr.yandex`), настроена IAM-аутентификация (`docker login`), выполнена публикация образа (`docker push`) и проверка развёртывания из реестра (`docker pull`).
* **Оркестрация в Kubernetes (`Deployment`, `Service`, `Scaling`, `Rolling Update` & `Rollback`):**
  * Развёрнут кластер Kubernetes `my-k8s-cluster`, написаны декларативные манифесты `k8s/deployment.yaml` и `k8s/service.yaml`.
  * Выполнено горизонтальное масштабирование подов (`replicas: 2 -> 5`), выкатка новой версии приложения `v2` без простоя (`kubectl set image` + `rollout status`) и мгновенный откат на `v1` (`kubectl rollout undo`).

## 🐞 Решенные проблемы (Troubleshooting)

1. **Таймаут при обращении к `auth.docker.io` / `registry-1.docker.io` из облачной ВМ:**
   * **Причина:** Сетевые ограничения доступа к Docker Hub с российских IP-адресов (`dial tcp ...:443: i/o timeout`).
   * **Решение:** Настройка официальных зеркал реестров в `/etc/docker/daemon.json` (`https://timeweb.cloud`, `https://gcr.io`) с перезапуском демона `docker`.

2. **Конфликт триальных квот Yandex Cloud при создании воркер-нод Managed Kubernetes:**
   * **Причина:** Группа узлов Managed Kubernetes требует минимальный размер диска воркер-ноды `>= 30 ГБ`, тогда как на триальном тарифе лимит в одной зоне ограничен `20 ГБ HDD` и `10 ГБ SSD` раздельно.
   * **Решение:** После проверки создания контрольной плоскости в Yandex Cloud развёрнут локальный кластер Kubernetes (`kind` — Kubernetes IN Docker) с загрузкой собранных образов (`kind load docker-image`) для полной отработки манифестов `Deployment`, `Service`, масштабирования, `Rolling Update` и `Rollback`.

## 📸 Визуализация

**Создание облачной ВМ `docker-host` для работы с контейнерами:**
![Yandex Cloud Docker Host VM](images/01-yc-docker-host-vm.png)

**Установка Docker Engine и проверка работы без `sudo`:**
![Docker Install Check](images/02-docker-install-check.png)

**Запуск контейнера `my-nginx` и просмотр логов (`docker ps`, `docker logs`):**
![Docker Run Nginx](images/03-docker-run-nginx.png)

**Проверка работы контейнеризированного Nginx в браузере:**
![Docker Nginx Browser](images/04-docker-nginx-browser.png)

**Сборка собственного Docker-образа `my-flask-app` из `Dockerfile`:**
![Docker Build Image](images/05-docker-build-image.png)

**Запуск контейнеров из образа `my-flask-app` на портах `5000` и `8080` (`-e PORT=8080`):**
![Docker Flask Containers](images/06-docker-flask-containers.png)

**Проверка ответа Flask-приложения из облачного контейнера в браузере:**
![Docker Flask Browser](images/07-docker-flask-browser.png)

**Создание реестра в Yandex Container Registry (`yc container registry create`):**
![YC Container Registry Create](images/08-yc-container-registry-create.png)

**Загрузка образа `my-flask-app:v1` в облачный реестр `cr.yandex` (`docker push`):**
![Docker Push YC Registry](images/09-docker-push-yc-registry.png)

**Развёртывание кластера Kubernetes и проверка готовности узла (`kubectl get nodes`):**
![K8s Cluster Nodes](images/10-yc-k8s-cluster-nodes.png)

**Применение манифестов `Deployment` и `Service`, проверка подов и доступа к приложению:**
![K8s Deploy and Service](images/11-k8s-deploy-and-service.png)

**Горизонтальное масштабирование приложения до 5 реплик (`kubectl scale`):**
![K8s Scale Replicas](images/12-k8s-scale-replicas.png)

**Обновление версии без простоя (`Rolling Update` -> `v2`) и откат (`Rollback` -> `v1`):**
![K8s Rolling Update and Rollback](images/13-k8s-rolling-update-rollback.png)

**Очистка кластера и удаление облачного реестра после завершения тестов:**
![Cleanup K8s and Registry](images/14-cleanup-k8s-and-registry.png)
