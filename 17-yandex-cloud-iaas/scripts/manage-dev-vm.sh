#!/bin/bash
# Автоматизация создания и парковки тестовой ВМ (Preemptible + Static IP + Snapshot)
# Cron для экономии бюджета в нерабочее время:
# 0 20 * * 1-5 /usr/local/bin/manage-dev-vm.sh stop
# 0 8  * * 1-5 /usr/local/bin/manage-dev-vm.sh start

ACTION=${1:-status}
VM_NAME="dev-test-vm"

case "$ACTION" in
  create)
    yc vpc address create --name dev-static-ip --external-ipv4 zone=ru-central1-a
    STATIC_IP=$(yc vpc address get dev-static-ip --format json | jq -r '.external_ipv4_address.address')
    yc compute instance create \
      --name "$VM_NAME" \
      --zone ru-central1-a \
      --platform standard-v3 \
      --cores 2 \
      --memory 4 \
      --preemptible \
      --create-boot-disk size=50,type=network-ssd,image-folder-id=standard-images,image-family=ubuntu-2204-lts \
      --network-interface subnet-name=my-subnet-a,nat-ip-version=ipv4,nat-address="$STATIC_IP" \
      --ssh-key ~/.ssh/id_ed25519.pub
    ;;
  snapshot)
    yc compute snapshot create --name "snap-${VM_NAME}-$(date +%Y%m%d-%H%M)" --disk-name "$VM_NAME"
    ;;
  stop)
    yc compute instance stop "$VM_NAME"
    ;;
  start)
    yc compute instance start "$VM_NAME"
    ;;
  *)
    yc compute instance list
    ;;
esac
