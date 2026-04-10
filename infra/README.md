# Terraform infrastructure

## Що створює цей репозиторій
- Cloudflare domain
- AWS Route53 hosted zone для піддомена
- 2 EC2 інстанси: web_server і app
- A записи для серверів
- Security groups для HTTP, HTTPS, SSH і порта 8080

## Перед запуском
Потрібно заповнити файл `terraform.tfvars`.

## Команди
```bash
terraform init
terraform plan
terraform apply

## Структура

infra/
├── main.tf
├── variables.tf
├── terraform.tfvars
├── providers.tf
├── backend.tf
├── outputs.tf
└── README.md