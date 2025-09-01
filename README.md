# Hybrid Cloud VPN with Automatic File Backup to AWS S3

## 📌 Project Overview

### Problem
Organizations often keep part of their infrastructure on-premises but also want to use cloud services for durability and scalability. The challenges are:
- How to securely connect on-prem systems to the cloud?
- How to automatically back up on-prem data to the cloud without manual intervention?

### Solution
This project demonstrates a **Hybrid Cloud setup**:
- **VirtualBox VM (Ubuntu Server)** = On-prem server  
- **AWS EC2 instance** = Cloud gateway  
- **WireGuard VPN** = Secure tunnel between on-prem and cloud  
- **Cronjob + AWS CLI** = Automatic backup of local files to an **S3 bucket**  

This mimics how real companies connect on-prem systems with cloud resources in production.

---

### Diagram

### Pictures/GIFs