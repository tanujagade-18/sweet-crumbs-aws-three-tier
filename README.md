# Sweet Crumbs – AWS Three-Tier Bakery E-Commerce

A full-stack bakery e-commerce website deployed on AWS using a three-tier architecture.

## Features

- Bakery product catalogue
- Dynamic menu connected to MySQL
- Shopping cart with quantity management
- Customer checkout and order placement
- Order tracking and order history
- Admin login and order management
- Order status updates
- Email notifications using AWS SNS

## AWS Architecture

1. WEB Tier – Amazon EC2 running Nginx reverse proxy.
2. APP Tier – Private Amazon EC2 running Java 17 and Apache Tomcat 10.1.
3. DB Tier – Private Amazon EC2 running MySQL 8.

## AWS Services

- Amazon VPC
- Public and Private Subnets
- Internet Gateway and NAT Gateway
- Security Groups and Network ACLs
- Amazon EC2
- AWS IAM
- AWS Systems Manager
- Amazon S3
- Amazon SNS
- Amazon CloudWatch
- VPC Flow Logs

## Technology Stack

- Java 17
- JSP
- Apache Tomcat 10.1
- MySQL 8
- MySQL Connector/J 9.3.0
- Nginx
- HTML, CSS and JavaScript
- Ubuntu Linux
- AWS CLI

## Monitoring and Backup

- CloudWatch CPU monitoring
- CloudWatch Agent for memory and disk metrics
- Six CloudWatch alarms for WEB and APP servers
- SNS email notifications
- MySQL schema and database backups in S3

## Database Tables

- bakery_products
- bakery_customers
- bakery_orders
- bakery_order_items
- bakery_messages

See schema.sql for the database structure.

## Environment Variables

Configure these variables on the APP server:

- DB_HOST
- DB_NAME
- DB_USER
- DB_PASSWORD
- ADMIN_USERNAME
- ADMIN_PASSWORD

See .env.example for the template. Never commit real credentials.

## Repository Structure

- JSP application pages
- index.html and style.css
- WEB-INF/web.xml
- lib/mysql-connector-j-9.3.0.jar
- schema.sql
- .env.example
- .gitignore

## Deployment Overview

1. Create VPC, subnets and routing.
2. Configure security groups and network access.
3. Deploy WEB, APP and DB EC2 instances.
4. Configure Nginx, Tomcat and MySQL.
5. Deploy the Java/JSP application.
6. Integrate AWS SNS notifications.
7. Configure S3 backups and CloudWatch monitoring.

## Security

- Private subnets for APP and DB tiers.
- Restricted database access through security groups.
- IAM role-based AWS permissions.
- Credentials stored outside application source code.

This is a portfolio and learning project. Additional production hardening and HTTPS configuration are required before commercial use.

## Author

Tanuja Santosh Gade

GitHub: https://github.com/tanujagade-18

LinkedIn: https://linkedin.com/in/tanuja-gade
