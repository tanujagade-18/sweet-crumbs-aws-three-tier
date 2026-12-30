# 🍰 Sweet Crumbs — AWS Three-Tier E-Commerce Application

A bakery e-commerce application deployed on **Amazon Web Services (AWS)** using a three-tier architecture with network isolation, secure communication, infrastructure monitoring, automated notifications and database backups.

This hands-on project demonstrates practical AWS Cloud Engineering skills, including VPC networking, EC2 administration, IAM, Linux, application deployment, monitoring and cloud infrastructure security.

---

## 📌 Project Overview

**Sweet Crumbs** is a bakery e-commerce application where customers can browse bakery products, add items to their cart, place orders and track their orders.

The infrastructure is designed using three separate tiers:

1. **Web Tier:** Nginx reverse proxy.
2. **Application Tier:** Apache Tomcat and Java application.
3. **Database Tier:** MySQL database.

Each tier is hosted on a separate Amazon EC2 instance inside a custom Amazon VPC.

### Project Highlights

- Three-tier AWS architecture.
- Public and private subnet segmentation.
- Secure communication between application tiers.
- Nginx reverse proxy configuration.
- Java application deployment on Apache Tomcat.
- MySQL database integration.
- CloudWatch CPU, memory and disk monitoring.
- CloudWatch alarms with SNS notifications.
- Database backups stored in Amazon S3.
- IAM role-based access for AWS services.
- GitHub source control and GitHub Actions workflow.

---

## 🏗️ AWS Architecture

The infrastructure uses a custom VPC with separate public and private subnets.

### Architecture Diagram

```mermaid
flowchart TB
    U[Customers / Internet]
    IGW[Internet Gateway]
    subgraph VPC["AWS VPC - 10.10.0.0/16"]
        subgraph PUBLIC["Public Subnets"]
            WEB["WEB Tier<br/>EC2 - Ubuntu<br/>Nginx"]
        end

        subgraph PRIVATE_APP["Private Application Subnet"]
            APP["APP Tier<br/>EC2 - Ubuntu<br/>Java + Apache Tomcat"]
        end

        subgraph PRIVATE_DB["Private Database Subnet"]
            DB["DB Tier<br/>EC2 - Ubuntu<br/>MySQL"]
        end

        NAT["NAT Gateway"]
    end

    U --> IGW
    IGW --> WEB
    WEB -->|Application traffic| APP
    APP -->|MySQL - Port 3306| DB
    WEB --> NAT
    APP --> NAT

    APP --> CW["Amazon CloudWatch"]
    WEB --> CW
    CW --> SNS["Amazon SNS"]
    DB --> S3["Amazon S3<br/>Database Backups"]
```

### Network Configuration

| Component | Configuration |
|---|---|
| VPC | enterprise-cloud-vpc |
| IPv4 CIDR | 10.10.0.0/16 |
| Public Subnet A | 10.10.1.0/24 |
| Public Subnet B | 10.10.2.0/24 |
| Private Subnet A | 10.10.11.0/24 |
| Private Subnet B | 10.10.12.0/24 |
| Web Server | Public Subnet A |
| Application Server | Private Subnet A |
| Database Server | Private Subnet B |

---

## ☁️ AWS Services Used

| AWS Service | Purpose |
|---|---|
| Amazon VPC | Custom network infrastructure |
| Public and Private Subnets | Network segmentation |
| Internet Gateway | Internet connectivity for public tier |
| NAT Gateway | Outbound connectivity from private subnets |
| Route Tables | Network traffic routing |
| Security Groups | Instance-level traffic control |
| Network ACLs | Subnet-level traffic filtering |
| VPC Flow Logs | Network traffic logging |
| Amazon EC2 | Hosting all three application tiers |
| AWS Systems Manager | Instance management |
| AWS IAM | Role-based access permissions |
| Amazon CloudWatch | Infrastructure monitoring |
| CloudWatch Alarms | CPU, memory and disk threshold monitoring |
| Amazon SNS | Email notifications |
| Amazon S3 | Database backup storage |
| GitHub | Source code management |
| GitHub Actions | Workflow automation |

---

## 🖥️ Three-Tier Infrastructure

### 1. Web Tier — Nginx

- Hosted on Amazon EC2.
- Ubuntu 24.04.
- Nginx web server.
- Deployed inside a public subnet.
- Configured as a reverse proxy to the application tier.

### 2. Application Tier — Java and Tomcat

- Hosted on a separate Amazon EC2 instance.
- Ubuntu 24.04.
- OpenJDK 17.
- Apache Tomcat 10.1.
- Deployed inside a private subnet.
- Handles application requests, shopping cart operations and order processing.

### 3. Database Tier — MySQL

- Hosted on a separate Amazon EC2 instance.
- Ubuntu 24.04.
- MySQL database.
- Deployed inside a private subnet.
- Stores application and bakery order information.
- Database access is restricted to the application tier through security group rules.

---

## 🔐 Network Security

Implemented security controls include:

- Public access is limited to the web tier.
- Application tier accepts application traffic from the web security group.
- Database tier accepts MySQL traffic from the application security group.
- Database server does not have a public IPv4 address.
- Network ACLs provide additional subnet-level traffic filtering.
- VPC Flow Logs provide network traffic visibility.
- IAM roles provide controlled AWS service access.

### Security Group Communication

| Security Group | Allowed Traffic |
|---|---|
| web-sg | HTTP 80 and HTTPS 443 from configured public sources |
| app-sg | Application traffic on port 8080 from web-sg |
| database-sg | MySQL port 3306 from app-sg |

---

## 📊 CloudWatch Monitoring and Alerts

Configured Amazon CloudWatch monitoring for the web and application EC2 instances.

The CloudWatch Agent collects custom memory and disk utilization metrics.

### Monitored Metrics

- CPU Utilization
- Memory Utilization
- Disk Utilization

### Configured CloudWatch Alarms

| Alarm | Server | Metric |
|---|---|---|
| SweetCrumbs-APP-CPU-High | APP | CPU |
| SweetCrumbs-APP-RAM-High | APP | Memory |
| SweetCrumbs-APP-Disk-High | APP | Disk |
| SweetCrumbs-WEB-CPU-High | WEB | CPU |
| SweetCrumbs-WEB-RAM-High | WEB | Memory |
| SweetCrumbs-WEB-Disk-High | WEB | Disk |

Configured threshold: 80%.

CloudWatch alarm notifications are connected to an Amazon SNS topic.

---

## 📧 Amazon SNS Notifications

Created an SNS topic:

`sweet-crumbs-new-orders`

Implemented email notification functionality for new bakery orders.

When a customer places an order, the application publishes a notification to the SNS topic using AWS permissions assigned through the EC2 IAM role.

An email subscription is configured and confirmed.

---

## 🗄️ Amazon S3 Database Backups

Created a dedicated S3 bucket:

`enterprise-cloud-db-backup-2026-tanuja`

Database backup files are stored in the `backups/` folder.

Example backup object:

`backups/enterprise_db_backup.sql`

### S3 Security Configuration

- Server-side encryption using Amazon S3 managed keys (SSE-S3).
- Block Public Access enabled.
- Bucket versioning was disabled at the time of project documentation.

---

## 🔄 GitHub and CI/CD

GitHub is used for source code management and project documentation.

GitHub Actions is used to automate the configured repository workflow.

Project repository includes:

- Application source files.
- Project documentation.
- Screenshot evidence.
- GitHub Actions workflow configuration.
- AWS architecture documentation.

---

## 🛠️ Challenges and Troubleshooting

Building this project involved practical troubleshooting and learning.

### 1. VPC and Network Connectivity

**Challenge:** Understanding communication between public and private subnets.

**Solution:** Configured route tables, Internet Gateway, NAT Gateway and security groups to control connectivity between tiers.

### 2. Application and Database Connectivity

**Challenge:** Establishing communication between the Java application and MySQL database.

**Solution:** Configured database connectivity, MySQL permissions and restricted network access through security groups.

### 3. IAM Permissions

**Challenge:** Allowing EC2 applications to access AWS services securely.

**Solution:** Configured IAM roles and restricted permissions for required AWS operations instead of embedding AWS access keys in application code.

### 4. CloudWatch Custom Metrics

**Challenge:** CPU metrics were available, but memory and disk utilization required additional configuration.

**Solution:** Installed and configured the CloudWatch Agent to publish custom infrastructure metrics.

### 5. SNS Integration

**Challenge:** Connecting application order notifications with Amazon SNS.

**Solution:** Configured an SNS topic, confirmed an email subscription and assigned the application EC2 role permission to publish notifications.

### 6. S3 Backup Security

**Challenge:** Storing database backups without exposing them publicly.

**Solution:** Used a private S3 bucket, server-side encryption and Block Public Access settings.

---

## 📸 Project Screenshots

The `screenshots/` directory contains project implementation evidence.

| Folder | Contents |
|---|---|
| `01-website` | Website pages and application functionality |
| `02-vpc-networking` | VPC, subnets, gateways, route tables and security |
| `03-ec2-servers` | Three EC2 instances and service status |
| `04-cloudwatch-monitoring` | Monitoring metrics and alarms |
| `05-sns-alerts` | SNS topic and email notifications |
| `06-s3-backups` | S3 database backup and security settings |
| `07-github-cicd` | GitHub repository, workflow and architecture |

---

## 💻 Technologies Used

- Amazon Web Services (AWS)
- Ubuntu Linux
- Nginx
- Java
- Apache Tomcat
- MySQL
- HTML, CSS and JSP
- Bash
- Git and GitHub
- GitHub Actions

---

## 🎓 Key Learning Outcomes

Through this project, I gained practical experience in:

- Designing and configuring AWS VPC networking.
- Deploying applications on multiple EC2 instances.
- Managing Linux servers and services.
- Configuring reverse proxy architecture.
- Connecting Java applications with MySQL.
- Implementing IAM role-based access.
- Monitoring EC2 infrastructure using CloudWatch.
- Configuring SNS notifications.
- Managing database backups using Amazon S3.
- Troubleshooting real infrastructure and application issues.
- Documenting cloud infrastructure using GitHub.

---

## 👩‍💻 Author

**Tanuja Gade**

Aspiring AWS Cloud Engineer

GitHub: https://github.com/tanujagade-18

LinkedIn: https://linkedin.com/in/tanuja-gade

---

⭐ If you find this project useful, feel free to explore the repository and share your feedback.

**Built as a hands-on AWS Cloud Engineering learning project.**
