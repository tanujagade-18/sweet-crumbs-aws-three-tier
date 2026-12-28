# Sweet Crumbs - AWS Three-Tier Architecture

```mermaid
flowchart TD
    U[Customers] --> WEB[Public WEB EC2 - Nginx]
    WEB -->|HTTP 8080| APP[Private APP EC2 - Java 17 Tomcat]
    APP -->|MySQL 3306| DB[Private DB EC2 - MySQL 8]
    WEB --> CW[CloudWatch Monitoring]
    APP --> CW
    CW --> SNS[SNS Email Alerts]
    DB --> S3[Amazon S3 Backups]
    WEB -.-> SSM[Systems Manager]
    APP -.-> SSM
    DB -.-> SSM
```

## AWS Services
- Amazon VPC, public and private subnets
- EC2, Internet Gateway and NAT Gateway
- Security Groups and Network ACLs
- CloudWatch, SNS and S3
- Systems Manager and VPC Flow Logs

## Application Stack
- Java 17, JSP and Apache Tomcat 10.1
- Nginx reverse proxy
- MySQL 8
- HTML, CSS and JavaScript
