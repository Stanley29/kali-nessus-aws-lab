# Kali Linux + Nessus on AWS (Terraform Deployment)

Цей проєкт автоматизує розгортання Kali Linux у AWS EC2 з автоматичною установкою Nessus за допомогою Terraform та PowerShell.  
Після виконання скрипту ви отримуєте повністю готовий інстанс Kali з Nessus, відкритими портами та можливістю підключення через SSH або веб-інтерфейс Nessus.

---

## 🚀 Функціонал

- Автоматичне створення структури Terraform
- Розгортання Kali Linux EC2 (офіційна AMI)
- Автоматична установка Nessus через `user-data`
- Відкриті порти:
  - **22** — SSH  
  - **8834** — Nessus Web UI  
  - **80/443** — HTTP/HTTPS  
  - **3389** — RDP (опціонально, якщо встановити XRDP)
- Генерація всіх необхідних Terraform-файлів
- Повністю автоматизований процес запуску

---

## 📁 Структура проєкту

Після запуску PowerShell-скрипта створюється така структура:

```
kali-nessus-aws-lab/
│
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── ec2-kali.tf
│
└── scripts/
└── user-data.sh

```


---

## 🛠️ Передумови

Перед запуском переконайтеся, що у вас є:

- AWS акаунт
- Створений AWS Key Pair (наприклад: `HrSolution_Key_Pair.pem`)
- Встановлений:
  - **Terraform**
  - **AWS CLI**
  - **PowerShell**
  - **OpenSSH client**

---

## ▶️ Запуск проєкту

### 1. Клонувати репозиторій або створити папку

```powershell
mkdir kali-nessus-aws-lab
cd kali-nessus-aws-lab

```

### 2. Покласти PowerShell-скрипт init_kali_project.ps1 у цю папку

### 3. Дозволити виконання скриптів

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

### 4. Запустити скрипт

```powershell
.\init_kali_project.ps1
```

Скрипт автоматично створить усі Terraform-файли та user-data.sh.

## 🌍 Розгортання в AWS

Перейдіть у папку Terraform:

```powershell
cd terraform
terraform init
terraform apply
```

Підтвердіть:

```Code
yes
```

Після успішного розгортання Terraform виведе:

```Code
kali_public_ip = <ваша IP адреса>
```



## 🔐 Підключення до Kali Linux через SSH

Перейдіть у каталог з вашим .pem ключем:

```powershell
cd "D:\path\to\keypair"
```

Встановіть права доступу (Windows):

```powershell
icacls ".\HrSolution_Key_Pair.pem" /inheritance:r
icacls ".\HrSolution_Key_Pair.pem" /grant:r "$($env:USERNAME):(R)"
```

Підключення:

``` powershell
ssh -i ".\HrSolution_Key_Pair.pem" kali@<PUBLIC_IP>
```



## 🕵️ Перевірка Nessus

Перевірити, чи встановлений Nessus:

```bash
dpkg -l | grep nessus
```

Перевірити статус сервісу:

```bash
systemctl status nessusd
```

Очікуєте:

```Code
active (running)
```

Перевірити порт:

``` bash
ss -tulnp | grep 8834
```


## 🌐 Вхід у Nessus Web UI

Відкрийте браузер:

```Code
https://<PUBLIC_IP>:8834
```

Ігноруйте попередження про сертифікат → Continue.

Далі:

1)Оберіть Nessus Essentials

2)Створіть акаунт

3)Введіть активаційний код

4)Дочекайтесь завантаження плагінів (5–10 хв)


## 🖥️ (Опціонально) Установка XRDP для RDP-доступу

У Kali:

```bash
sudo apt update
sudo apt install -y xrdp xfce4
sudo systemctl enable xrdp
sudo systemctl start xrdp
```

Після цього можна підключатися через Windows RDP:

```Code
mstsc → <PUBLIC_IP>
```


## 🧹 Видалення інфраструктури

У Terraform:

```powershell
terraform destroy
```

Підтвердіть:

```Code
yes
```


## 📌 Примітки
- Проєкт використовує офіційну Kali AMI з AWS Marketplace.

- Тип інстансу: t3.medium (сумісний з Kali AMI).

- Security Group створюється автоматично.

- Nessus встановлюється через user-data.sh.

## 📄 Ліцензія

Проєкт доступний для вільного використання в навчальних та дослідницьких цілях.

