\# Strapi Deployment on AWS Using Terraform



This project demonstrates how to deploy Strapi (Headless CMS) on an AWS EC2 instance using Terraform for infrastructure provisioning. The EC2 instance is bootstrapped with Node.js 20 and other required tools through a cloud-init user\_data script. Strapi is then installed and run directly on the EC2 instance.



The goal of this project is to provision the required infrastructure using Terraform, and then deploy a working Strapi application accessible over the internet.



---



\## 1. Architecture Overview



\### Infrastructure Provisioned by Terraform

\- AWS EC2 Instance (Amazon Linux 2023, t3.micro)

\- 20GB gp3 EBS root volume

\- Security Group allowing:

&nbsp; - Port 22 (SSH)

&nbsp; - Port 1337 (Strapi)

\- SSH Key Pair

\- Latest Amazon Linux 2023 AMI



\### Bootstrapping via user\_data

\- System update

\- Installation of Node.js 20

\- Installation of Git and tmux

\- Creation of a 1GB swap file for stability during Strapi installation



\### Manual Application Deployment on EC2

\- Create a Strapi project using the official Strapi CLI

\- Configure Strapi to listen on 0.0.0.0 and port 1337

\- Run Strapi using `npm run develop` so it is publicly accessible



---

