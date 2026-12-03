# CSTU Room Booking System - CS361 Term Project

**Room Reservation & Utilization Management System — CS361 Cloud-Based Software Architecting**

![Release](https://img.shields.io/badge/release-V7-blue) ![Runtime](https://img.shields.io/badge/Lambda-Python%203.13-orange) ![Database](https://img.shields.io/badge/Database-MySQL%208.4-blue) ![IaC](https://img.shields.io/badge/IaC-AWS%20SAM-orange)

- **Website:** [CSTU Room Booking System](https://main.dwpvz1uwnoah0.amplifyapp.com)
- **Repository:** [cs361-term-project](https://github.com/natcha6709650011/cs361-term-project)
- **Release:** [v7-integration](https://github.com/natcha6709650011/cs361-term-project/tree/v7-integration)
- **Latest integrated release:** 3 ธันวาคม 2569 (`bd06b48`, PR #63)

## Architecture
<p align="center">
  <img src="Architecture/CS361_Architecture_Diagram_V7.png"
       alt="V7 Architecture"
       width="900">
</p>

## Project Vision

### Problem & Objective

สาขาวิชามีห้องหลายประเภทที่มีความจุ อุปกรณ์ และข้อกำหนดการใช้งานแตกต่างกัน การตรวจสอบห้องว่างและจัดการคำขอจองผ่านหลายช่องทางอาจทำให้เกิดการจองซ้อนและติดตามการใช้งานได้ยาก ระบบนี้จึงเป็นศูนย์กลางสำหรับค้นหาห้อง จอง อนุมัติ จัดการห้อง และติดตามสถานะการเข้าใช้งาน โดยคำนึงถึงสิทธิ์ผู้ใช้ ความถูกต้องของข้อมูล และต้นทุนการให้บริการบน Cloud

### User Roles

| Role | ความสามารถ |
| --- | --- |
| Guest | ดูรายการห้องและรายละเอียดที่เปิดเผยได้โดยไม่ต้องเข้าสู่ระบบ |
| Student / Employee | เข้าสู่ระบบด้วยบัญชี TU ค้นหาและจองห้องตาม Room Policy ติดตาม แก้ไข ยกเลิก และ Check-in ตามเงื่อนไข |
| `APPROVER` | ตรวจสอบและอนุมัติหรือปฏิเสธคำขอจองตามสิทธิ์ |
| `FACILITY_ADMIN` | จัดการข้อมูลห้อง กติกาการจอง ตารางประจำ การปิดห้อง และติดตามรายการจองตามสิทธิ์ |

สิทธิ์พิจารณาจากข้อมูลผู้ใช้ เช่น ประเภทผู้ใช้ ระดับการศึกษา และ Role/Policy ในฐานข้อมูล ไม่ใช้การซ่อนปุ่มใน Frontend เป็นกลไกควบคุมสิทธิ์เพียงอย่างเดียว

## Table of Contents

- [V1 — Room Information](#v1--room-information)
- [V2 — Room Availability Search](#v2--room-availability-search)
- [V3 — Room Reservation & Approval](#v3--room-reservation--approval)
- [V4 — Room Reservation & Utilization Management](#v4--room-reservation--utilization-management)
- [V5 — Infrastructure & Deployment Automation](#v5--infrastructure--deployment-automation)
- [V6 — Performance & Cost Optimization](#v6--performance--cost-optimization)
- [V7 — System Integration](#v7--system-integration)
- [Repository Structure](#repository-structure)
- [Getting Started](#getting-started)
- [Engineering Workflow & Evidence](#engineering-workflow--evidence)
- [Limitations & Future Work](#limitations--future-work)

> แต่ละ Version ด้านล่างอธิบายขอบเขตและการเปลี่ยนแปลงจากรุ่นก่อนหน้า ไม่ใช่การรับรองว่าทุก Requirement ในแต่ละรุ่นผ่านการทดสอบครบทุกกรณี ส่วนคำสั่งใช้งานและ API ให้ยึด V7 เป็นหลัก

---

## V1 — Room Information

### Objective

สร้างระบบกลางให้ผู้ใช้ทั่วไปเข้าถึงข้อมูลพื้นฐานของห้องได้โดยไม่ต้อง Login เพื่อเป็นพื้นฐานของระบบค้นหา จอง และบริหารจัดการห้องในรุ่นถัดไป

### In Scope

- แสดงรายการห้องและหน้ารายละเอียดห้อง เช่น หมายเลขห้อง ประเภท ความจุ อุปกรณ์ สิ่งอำนวยความสะดวก และกติกาการใช้งาน
- เตรียมข้อมูลห้องและเชื่อมต่อฐานข้อมูลสำหรับการอ่านข้อมูล
- จัดเตรียม Frontend และ Backend บน AWS สำหรับการให้บริการข้อมูล

### Architecture & Data Ownership

- Frontend บน AWS Amplify ส่งคำขอผ่าน API Gateway ไปยัง Lambda สำหรับอ่านข้อมูลห้อง
- ข้อมูลห้องและประเภทห้องจัดเก็บใน `rooms` และ `room_types` ใน Amazon RDS MySQL
- ภาพห้องแยกเก็บใน Amazon S3 ตามแนวทางของระบบ
- ผู้ใช้ทั่วไปเป็น External Actor หลัก โดยระบบเน้นอ่านข้อมูล ไม่เปิดให้ผู้ใช้ทั่วไปสร้างหรือแก้ไขข้อมูลต้นทาง

### Out of Scope (V1)

Authentication, Availability Search ตามช่วงเวลา, Booking, Approval, Room Management, Check-in, No-show และ Utilization Analytics ยังไม่ใช่ขอบเขตหลักของ V1

### Result

วางพื้นฐานสำหรับการแสดงข้อมูลและรายละเอียดห้อง เพื่อนำข้อมูลเดิมไปใช้ในการค้นหาห้องว่างใน V2

---

## V2 — Room Availability Search

### Objective

ต่อยอดการดูข้อมูลห้องให้สามารถค้นหาห้องที่ตรงตามวัน เวลา ความจุ และประเภทห้อง โดยตรวจสอบข้อมูลตารางการใช้งานในช่วงเวลาที่ผู้ใช้ต้องการ

### In Scope

- ระบุวันที่ เวลาเริ่มต้น เวลาสิ้นสุด ความจุขั้นต่ำ และประเภทห้อง
- แสดงผลการค้นหาห้องและเชื่อมไปยังหน้ารายละเอียดห้อง
- แสดงตารางการใช้ห้องเพื่อช่วยตรวจสอบช่วงเวลาที่ว่างหรือมีการใช้งาน

### Architecture & Data Flow

1. Frontend ส่ง Search Criteria ไปยัง API Gateway
2. Search Lambda สร้างเงื่อนไขค้นหาและตรวจสอบช่วงเวลาทับซ้อนกับข้อมูลใน RDS
3. ส่งรายการห้องที่ตรงเงื่อนไขกลับไปแสดงบน Frontend

ใช้ `rooms` และ `room_types` ต่อจาก V1 และเพิ่มข้อมูลตารางการใช้งาน โดยข้อกำหนดเดิมของ V2 กล่าวถึง `room_schedules`; ระบบรุ่นถัดมาใช้ `bookings` และข้อมูลตาราง/การปิดห้องที่เกี่ยวข้องเป็นส่วนหนึ่งของการตรวจ Availability

### Out of Scope (V2)

การ Login, สร้าง/แก้ไข/ยกเลิกการจองจริง, Approval, Check-in และการจัดการห้องโดยผู้ดูแลเป็นขอบเขตของรุ่นถัดไป

### Result & Evidence

เพิ่มความสามารถในการค้นหาห้องและดู Schedule โดยยังไม่สร้างรายการจองจริงในขอบเขต V2

- [Issue #34](https://github.com/natcha6709650011/cs361-term-project/issues/34)
- [Issue #35](https://github.com/natcha6709650011/cs361-term-project/issues/35)

---

## V3 — Room Reservation & Approval

### Objective

เปลี่ยนจากระบบค้นหาห้องเป็นระบบที่ผู้ใช้สามารถจองห้องจริง พร้อมยืนยันตัวตน ตรวจสอบสิทธิ์ และจัดการกระบวนการอนุมัติ

### In Scope

- Login ผ่าน TU API และใช้ JWT เพื่อระบุตัวตนของผู้ใช้
- สร้าง แก้ไข ยกเลิก และติดตามรายการจองของตนเองตามเงื่อนไข
- ตรวจสอบสิทธิ์ตามประเภทผู้ใช้ ระดับการศึกษา บทบาท และ Room Policy
- ผู้มีบทบาท `APPROVER` สามารถอนุมัติหรือปฏิเสธคำขอจอง
- ตรวจสอบ Conflict ระหว่างรายการจอง เพื่อป้องกันช่วงเวลาทับซ้อน
- วาง Workflow และข้อมูลสำหรับผู้ดูแลสถานที่ โดยขยายการจัดการห้องใน V4

### Architecture & Data Ownership

- เพิ่ม Authentication Lambda, JWT Authorizer, Room Permission และ Booking/Approval Logic
- ใช้ TU API เป็นแหล่งยืนยันตัวตนและข้อมูลผู้ใช้ ส่วนสิทธิ์และสถานะการจองอ้างอิงจาก Database
- ใช้ข้อมูล `users`, `roles`, `user_roles`, `room_policies`, `bookings` และ `booking_approvals` ตาม schema ที่พัฒนาต่อมา
- ตรวจสอบช่วงเวลาทับซ้อนภายใน Transaction โดยคงการ Lock ข้อมูลที่เกี่ยวข้องเมื่อมีคำขอพร้อมกัน

### Out of Scope (V3)

Check-in, Automatic No-show, Actual Usage Tracking และการจัดการห้องผ่านหน้าเว็บแบบครบถ้วนเป็นส่วนที่ต่อยอดใน V4; Utilization Analytics เชิงลึกยังไม่อยู่ในขอบเขตหลัก

### Result & Evidence

รองรับกระบวนการจองและอนุมัติตามบทบาท ทำให้ระบบสามารถใช้จัดการคำขอจองจริงได้

- [Issue #39](https://github.com/natcha6709650011/cs361-term-project/issues/39)
- [Issue #41](https://github.com/natcha6709650011/cs361-term-project/issues/41)
- [Issue #42](https://github.com/natcha6709650011/cs361-term-project/issues/42)
- [Issue #51](https://github.com/natcha6709650011/cs361-term-project/issues/51)

---

## V4 — Room Reservation & Utilization Management

### Objective

ขยายระบบจองให้รองรับการบริหารห้อง การตรวจสอบการเข้าใช้งานจริง และการจัดการ No-show โดยไม่ต้องพึ่งการติดตามด้วยมือทั้งหมด

### In Scope

- เพิ่ม Filter ด้านอุปกรณ์และเงื่อนไขการใช้งาน พร้อมหมายเหตุในการจอง
- จัดการข้อมูลห้อง รูปภาพ สถานะห้อง Room Policy, Fixed/Recurring Schedule และ Room Closure ตามสิทธิ์ผู้ดูแล
- รองรับ Check-in, ข้อมูลเวลาเข้าใช้งาน และ Admin Booking Monitoring
- ใช้ JWT ผ่าน HttpOnly Cookie และตรวจสิทธิ์ที่ Backend
- เพิ่ม EventBridge Scheduler สำหรับตรวจ No-show และติดตามสถานะการใช้งาน

### Booking Lifecycle

สำหรับ Flow ปัจจุบันที่ต่อยอดจาก V4:

```mermaid
flowchart TD
    P[Pending booking] -->|Approve| A[Approved / NOT_CHECKED_IN]
    P -->|Reject| R[Rejected]
    A -->|Check-in within allowed window| C[Approved / CHECKED_IN]
    A -->|No check-in after 30 minutes| N[no_show / NO_SHOW]
    C -->|Scheduled end time| D[Approved / COMPLETED]
```

- การ Check-in ใช้ช่วงเวลาเริ่มจองจนถึงก่อนครบ 30 นาทีตามเงื่อนไข API
- เมื่อหมดเวลาจอง Scheduler สามารถเปลี่ยนสถานะเป็น `COMPLETED` โดยไม่ต้องให้ผู้ใช้กด Check-out
- แนวคิด End Usage ใน V4 เดิมยังมี API เพื่อความเข้ากันได้ แต่ไม่ใช่ขั้นตอนที่ผู้ใช้ต้องทำใน V7
- การติดตามสถานะและเวลาเข้าใช้งานยังไม่เท่ากับการวิเคราะห์ Utilization เชิงลึก และข้อมูล `actual_usage_end` อาจไม่ครบในกรณี Automatic Completion

### User Feedback & Result

การทดสอบกับผู้ใช้จริงใน V4 วันที่ 2 พฤศจิกายน 2569 ครอบคลุมการค้นหาห้อง ส่งคำขอจอง ตรวจสอบสถานะ อนุมัติ และติดตามการใช้ห้อง ตามกรณี TC1/TC2 ในรายงานของทีม

Feedback เรื่องช่วงเวลาที่ผ่านไปแล้วนำไปปรับการแสดงตารางเป็นสีเทาและระบุว่าเวลาผ่านแล้ว ส่วน Notification สำหรับผู้อนุมัติและผู้จองยังเป็น Future Work

### Out of Scope (V4)

Dashboard เชิงวิเคราะห์ Utilization, การพยากรณ์การใช้ห้อง และ Notification ที่ครบทุก Workflow ยังเป็นงานพัฒนาต่อ

---

## V5 — Infrastructure & Deployment Automation

### Objective

ลดการตั้งค่า AWS ด้วยมือ ทำให้ Build, Validation และ Deployment ทำซ้ำได้ผ่าน Version Control พร้อมยกระดับการจัดการ Secrets และ Security โดยคงความสามารถจาก V1–V4

### In Scope & Key Changes

- ใช้ AWS SAM และ CloudFormation กำหนด Application Infrastructure เป็น Code แทนการตั้งค่า Lambda/API ทีละตัวผ่าน Console
- จัดเตรียม `scripts/deploy.ps1` สำหรับทดสอบ ตรวจสอบ Build และสร้าง Deployment Preview
- เพิ่ม Automated Tests สำหรับ configuration, route, source และ security checks
- จัดการ JWT Private Key, TU API Key และ Database Password ผ่าน Secrets Manager; ปิด Mock Login โดยค่าเริ่มต้นและจำกัดให้ใช้เฉพาะ dev เมื่อเปิดอย่างชัดเจน
- เพิ่ม Local Database Bootstrap สำหรับเตรียม Schema และ Seed Data แยกจาก RDS
- ใช้ Docker สำหรับ Build Lambda Packages ให้สอดคล้องกับ runtime และทดสอบฐานข้อมูลในสภาพแวดล้อมแยก

### IaC Scope

| Managed by SAM/CloudFormation | Prepared separately / manual steps |
| --- | --- |
| Lambda Functions, HTTP API/Routes, Authorizer, IAM Roles/Policies, PyMySQL Layer, Secret resource definitions, EventBridge Scheduler | Existing RDS, VPC/Subnets/Security Groups, NAT Gateway, S3 image bucket, Amplify hosting/rewrite, DB secret และการ provision ค่า Secret จริง, การตั้งค่า AWS Profile และการอนุมัติ Change Set |

การ Deploy ซ้ำได้รับการยืนยันบน Stack เดิม `cstu-room-booking-v5-dev` ไม่ใช่การสร้าง AWS Account หรือ Infrastructure ทั้งหมดจากศูนย์

### Configuration & Secrets

ไฟล์หลักคือ [`infrastructure/template.yaml`](infrastructure/template.yaml) และ [`infrastructure/samconfig.toml`](infrastructure/samconfig.toml) ต้องเตรียม Parameter ให้สอดคล้องกับ Environment ของทีมก่อน Deploy

| Parameter | Purpose |
| --- | --- |
| `Environment`, `DBHost`, `DBName`, `DBPort`, `DBUser` | Environment และการเชื่อมต่อ RDS |
| `DBPasswordSecretArn` | อ้างอิง Secret ที่มีค่า `password` ผ่าน CloudFormation dynamic reference |
| `VpcSubnetIds`, `VpcSecurityGroupIds` | Network access ของ Lambda |
| `ImageBucketName` | S3 image bucket เดิม |
| `FrontendOrigin`, `TuApiUrl` | CORS origin และ TU API endpoint |
| `MockLoginEnabled` | ต้องเป็น `false` สำหรับระบบที่เปิดให้ใช้งานจริง |
| `NoShowScheduleState` | `ENABLED` สำหรับ V7 Stack ปัจจุบัน; ต้องไม่เปิดคู่กับ Scheduler เดิมที่ใช้ DB เดียวกัน |

JWT Private Key และ TU API Key อยู่ใน Secrets Manager; Public Key ที่ใช้ตรวจสอบ JWT อยู่ใน Lambda Package ให้ผู้ดูแลจัดเตรียมค่า Secret ผ่านช่องทางที่ได้รับอนุญาต ไม่ใส่ Secret Value ลง README, Git, Log หรือ Screenshot

### 1. Local Validation and Build

รันจาก Root ของ Repository:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force
.\scripts\deploy.ps1
```

Script ตรวจ Tools/Docker, รัน Tests, SAM Validation และ Container Build ตามลำดับ โดย **ไม่ Deploy ขึ้น AWS เมื่อไม่ใส่ `-Preview`**

หรือเรียกแต่ละขั้นแยกกัน:

```powershell
py -m unittest discover -s tests -v
sam validate --lint -t infrastructure/template.yaml
sam build --use-container -t infrastructure/template.yaml
```

### 2. Create Deployment Preview (authorized maintainer only)

```powershell
$Profile = "cs361-dev"
$Region = "us-east-1"
$Stack = "cstu-room-booking-v5-dev"

aws sts get-caller-identity --profile $Profile --region $Region
.\scripts\deploy.ps1 -Profile $Profile -Region $Region -StackName $Stack -Preview
```

Preview สร้าง Change Set และอาจอัปโหลด Build Artifacts ไปยัง S3 แต่ไม่ Execute Change Set อัตโนมัติ ตรวจชื่อ Account/Region/Stack และ Resource Changes ให้ครบ โดยเฉพาะ Replacement/Deletion, Secrets, IAM, API และ Scheduler ก่อนดำเนินการ

### 3. Approve and Execute Reviewed Change Set

เมื่อทีมตรวจสอบ Change Set และอนุมัติแล้ว ให้ผู้ดูแลใช้ชื่อ Change Set ที่สร้างขึ้นจริงจากขั้นตอนก่อนหน้า ไม่ใช้ชื่อเก่าจากหลักฐานย้อนหลัง

```powershell
$ChangeSet = Read-Host "Reviewed change set name"
aws cloudformation describe-change-set --stack-name $Stack --change-set-name $ChangeSet --profile $Profile --region $Region
```

หลังตรวจผลและได้รับอนุมัติจึง Execute:

```powershell
aws cloudformation execute-change-set --stack-name $Stack --change-set-name $ChangeSet --profile $Profile --region $Region
aws cloudformation wait stack-update-complete --stack-name $Stack --profile $Profile --region $Region
aws cloudformation describe-stacks --stack-name $Stack --profile $Profile --region $Region --query "Stacks[0].StackStatus" --output text
```

เกณฑ์สำเร็จ: `UPDATE_COMPLETE` และผ่าน Smoke Tests หลัง Deploy หาก Preview ไม่มีการเปลี่ยนแปลง ไม่ต้อง Execute Change Set ว่าง

### Deployment Workflow & Evidence

```mermaid
flowchart LR
    G[Git / PR Review] --> T[Automated Tests]
    T --> V[SAM Validate]
    V --> B[Docker SAM Build]
    B --> P[Change Set Preview]
    P --> A[Manual Review & Approval]
    A --> D[CloudFormation Execute]
    D --> S[Smoke Tests / Monitoring]
```

- 2 ธ.ค. 2569: V5 Automated Tests 40/40, SAM Build สำเร็จ และ Change Set `samcli-deploy1796201381` ถูก Execute บน Stack เดิม; `UPDATE_COMPLETE` เวลา 15:58:06 น. (UTC+7)
- 3 ธ.ค. 2569: V7 Automated Tests 42/42, SAM Validation และการทดสอบ Build ซ้ำสำเร็จ; API/Scheduler Cutover สำเร็จ
- Git Tag: [`v5-automation`](https://github.com/natcha6709650011/cs361-term-project/tree/v5-automation), [`v6-performance-cost`](https://github.com/natcha6709650011/cs361-term-project/tree/v6-performance-cost), [`v7-integration`](https://github.com/natcha6709650011/cs361-term-project/tree/v7-integration)

ผล Deployment Events, Preview/Execution Logs, Bootstrap Logs และ Screenshots อยู่ในชุดหลักฐานรายงานของทีม ซึ่งแยกจาก Source Repository

### Local Database Bootstrap & Result

```powershell
.\scripts\test-db-bootstrap.ps1
```

Script สร้าง MySQL 8.4 Container ชั่วคราวด้วยรหัสผ่านที่สุ่มขึ้นมา นำเข้า `database/bootstrap-local.sql` ตรวจ Schema/Seed Data และลบ Container หลังทดสอบ ไม่เขียนข้อมูลลง RDS จริง

Expected result:

```text
BOOKING SCHEMA PARITY PASSED: booking_source and 2 indexes
BOOTSTRAP PASSED: 13:9:22:2:36:2:0:0:1
```

| Validation | Expected |
| --- | ---: |
| Tables | 13 |
| Room types / Rooms | 9 / 22 |
| Roles / Room policies | 2 / 36 |
| Room connections | 2 |
| Users / Bookings | 0 / 0 |

ตรวจ `actual_usage_end`, `booking_source` และ Index `idx_schedule_lookup`, `idx_bookings_user_status` ด้วย ผลนี้ไม่ใช่การยืนยัน Schema Parity ของทุกตารางกับ Production

### Scope Limitation & Release

ระบบพิสูจน์การ Deploy ซ้ำบน Stack เดิมและสร้าง Local Database ซ้ำได้ ไม่ใช่ Full Infrastructure Provisioning จาก AWS Account ใหม่ ทั้งนี้ V5 ยังมีขั้นตอน provision Secrets และการอนุมัติ Deployment ด้วยมือ

- [V5 Infrastructure Setup — PR #60](https://github.com/natcha6709650011/cs361-term-project/pull/60)
- [V5 Automation Completion — PR #61](https://github.com/natcha6709650011/cs361-term-project/pull/61)
- [Release: v5-automation](https://github.com/natcha6709650011/cs361-term-project/tree/v5-automation)

---

## V6 — Performance & Cost Optimization

### Objective

วิเคราะห์และลด Bottleneck ของ Critical Paths ได้แก่การอ่านข้อมูลห้อง (เส้นทางที่เรียกบ่อย) และการจอง (เส้นทางที่ต้องรักษาความถูกต้องของข้อมูล) โดยไม่เพิ่มขนาด RDS หรือ Lambda Memory และลดต้นทุน Resource ที่ไม่จำเป็น

### In Scope & Approach

- ใช้ Locust เพื่อจำลองผู้ใช้หลายคน พร้อมเก็บ Response Time, P95/P99, RPS และ Failure Rate
- ใช้ CloudWatch และ InnoDB diagnostics ระบุปัญหา Database Connection Overhead และ Transaction Deadlock
- วิเคราะห์ AWS Cost Explorer และ Resource Dependencies ก่อนนำทรัพยากรที่ไม่ใช้แล้วออก

### V6 Critical Paths & Bottlenecks

| Bottleneck | Evidence | Optimization |
| --- | --- | --- |
| Database connection overhead | CloudWatch Read Lambda Duration และ `room_perf` timing แสดงต้นทุนการสร้าง Connection ใหม่ | Reuse PyMySQL Connection ภายใน warm execution environment, reconnect เมื่อจำเป็น และ idle timeout 30 วินาที |
| Transaction deadlock | Locust พบ 60 HTTP 500 ใน POST /bookings; CloudWatch พบ MySQL error 1213 และ InnoDB lock diagnostics | Rollback และ retry ทั้ง transaction สูงสุด 3 attempts ด้วย exponential backoff + jitter โดยรักษา Conflict Lock |
| Recurring infrastructure cost | Cost Explorer และ Resource Inventory | Release idle EIP, schedule deletion of unused secrets; คง NAT ไว้เพื่อรักษา Authentication |

### Before–After Results

ใช้ตัวเลขจาก Locust HTML Final Reports ทั้งสี่รอบเป็นหลัก (CSV อาจบันทึกคนละจังหวะ)

| Metric | Read Before | Read After | Mixed Before | Mixed After |
| --- | ---: | ---: | ---: | ---: |
| Requests | 14,495 | 16,142 | 14,518 | 15,933 |
| Failures | 0 | 0 | 60 | 0 |
| Mean latency (ms) | 555.51 | 295.02 | 549.49 | 320.80 |
| P95 (ms) | 600 | 310 | 600 | 460 |
| P99 (ms) | 650 | 370 | 1,000 | 550 |
| Requests/sec | 20.10 | 22.38 | 20.12 | 22.10 |

- Mean latency ลดลง 46.89% สำหรับ Read และ 41.62% สำหรับ Mixed
- Mixed booking failures ลดจาก 60/2,966 เป็น 0/3,187; พบ retry สำเร็จ 53/53 กรณีใน CloudWatch ของรอบหลังปรับปรุง
- Lambda Billed Duration ของ GetRooms/GetDetail ลดลงประมาณ 94–96% ใน Mixed benchmark โดยยังคง Memory 128 MB
- RDS instance/storage และ Lambda Memory ไม่ได้เพิ่มขนาด

Mixed baseline วันที่ 18 พ.ย. 2569 และการทดสอบหลังปรับปรุงวันที่ 2 ธ.ค. 2569 มี Workload shape ใกล้เคียงกัน แต่บัญชีทดสอบ ข้อมูลฐานข้อมูล และเวลาแตกต่างกัน จึงไม่ใช่ Controlled A/B Test สมบูรณ์ และไม่ควรตีความว่าระบบจะไม่เกิด Deadlock หรือ Failure อีก

### Cost Optimization

| Action | Estimated recurring saving (USD / 30 days) |
| --- | ---: |
| Release unused Elastic IP 1 address | $3.60 |
| Schedule deletion of 10 unused Secrets | $4.00 |
| **Total estimated resource savings** | **$7.60** |

Historical gross cost เดือนพฤศจิกายน 2569 = **$62.29** ก่อนเครดิต; หากเงื่อนไขการใช้งานและราคาคงเดิม คาดการณ์หลัง Cleanup = **$54.69/เดือน** หรือลดลงประมาณ **12.2%** (ไม่ใช่บิลหลังปรับปรุงที่วัดครบเดือน และไม่รวมผลประหยัด Lambda Compute ที่ยังไม่ได้แปลงเป็นค่าใช้จ่ายจริง)

NAT Gateway ยังเป็นต้นทุนหลักและยังคงใช้งานอยู่ เนื่องจาก UserAuth ภายใน VPC ต้องเข้าถึง TU API และ Secrets Manager แนวทางแยก Authentication กับ Database Access วิเคราะห์ไว้แล้ว แต่ยังไม่ได้ Deploy และไม่นับเป็นผลประหยัดจริง

Pricing references: [AWS VPC](https://aws.amazon.com/vpc/pricing/) · [AWS Secrets Manager](https://aws.amazon.com/secrets-manager/pricing/)

### Reproduce Performance Test

[`locustfile_v6.py`](locustfile_v6.py) ใช้ Locust แบบ single-process, wait time 1–3 วินาที, spawn rate 5 users/s และ Load Shape 10 → 20 → 40 → 80 users (ประมาณ 12 นาที)

**ต้องได้รับอนุญาตจากทีมก่อน Load Test แม้เป็น Read-only** และเลือก Environment ที่เหมาะสม ไม่รันบน Production ระหว่างที่มีการใช้งานจริงโดยไม่วางแผน

```powershell
py -m venv .venv
.\.venv\Scripts\python.exe -m pip install locust==2.47.0
$env:CS361_LOADTEST_MODE = "read"
$env:CS361_TEST_HOST = Read-Host "Authorized test HTTPS API origin (no path)"
.\.venv\Scripts\locust.exe -f locustfile_v6.py --host $env:CS361_TEST_HOST --headless --html read-test.html --csv read-test
```

Read mode เป็นค่าเริ่มต้น ใช้ `GET /rooms` และ `GET /rooms/{room_number}` ในสัดส่วนเท่ากัน ไม่มีการสร้าง Booking

Mixed mode ใช้ Read/Write 40/40/20 และต้องกำหนด `CS361_LOADTEST_MODE=mixed`, `CS361_ALLOW_WRITES=YES`, `CS361_TEST_HOST`, `CS361_LOADTEST_START_DATE` (วันที่อนาคตที่สงวนสำหรับการทดสอบ) และ `CS361_TEST_SESSIONS` (path ไปยังไฟล์ JSON นอก Repo ที่มี session ของบัญชีทดสอบที่ได้รับอนุญาต 1–5 บัญชี) โดยต้องผ่าน `py locustfile_v6.py --preflight` ก่อน ใช้ Python Environment เดียวกับที่ติดตั้ง Locust

Mixed test สร้าง Booking จริง จึงต้องตรวจ Room Policy, สงวนข้อมูล/เวลาและบัญชีทดสอบ แยกข้อมูลด้วย Run ID และวางแผนสำรอง/ลบเฉพาะรายการทดสอบที่ตรวจสอบแล้ว ห้ามนำ Production signing key มาออก Token สำหรับ Load Test และห้าม Commit Session File หรือ Raw Logs ที่มีข้อมูลลับ

### Result & Release

- [Connection Reuse — Commit 6c0d87d](https://github.com/natcha6709650011/cs361-term-project/commit/6c0d87d)
- [Deadlock Retry — Commit 57a4775](https://github.com/natcha6709650011/cs361-term-project/commit/57a4775)
- [V6 Performance & Cost — PR #62](https://github.com/natcha6709650011/cs361-term-project/pull/62)
- [Release: v6-performance-cost](https://github.com/natcha6709650011/cs361-term-project/tree/v6-performance-cost)

ผลการประหยัดจาก EIP และ Secrets เป็นประมาณการที่อ้างอิง Resource Cleanup ที่ดำเนินการจริง ไม่รวมการถอด NAT Gateway ที่ยังไม่ได้ทำ และยังไม่มีบิลหลังปรับปรุงครบเดือน

---

## V7 — System Integration

### Objective

รวมความสามารถของระบบจองห้อง V1–V4, IaC/Security จาก V5 และ Performance/Cost Optimization จาก V6 ให้ใช้งานร่วมกันบน Production Backend เดียวกัน พร้อมตรวจสอบ Compatibility, Access Control, Scheduler และเส้นทางการทำงานหลักของระบบ

### In Scope & Key Changes

- รวม V5 และ V6 เข้าสู่ `main` แล้วพัฒนา Integration แยก Branch ก่อน Merge V7
- เพิ่ม Backward-compatible Route สำหรับ Room Schedule และ JWT Authorization ให้ Availability Search
- เปลี่ยน Amplify Rewrite ให้ชี้ไปยัง HTTP API ที่ SAM จัดการ และย้ายการประมวลผล No-show ไปยัง Scheduler ที่จัดการผ่าน IaC
- ทดสอบระบบร่วมกันบน Production และ Local Mock Environment ที่แยก Database และ JWT Key
- คง NAT Gateway และ Legacy Resources ไว้เพื่อรักษาเสถียรภาพและรองรับ Rollback

### Current Features & Scope

| Feature | สถานะใน V7 |
| --- | --- |
| Room Information & Availability Search | รองรับรายการห้อง รายละเอียด ตารางเวลา และ Filter ตามวัน เวลา ความจุ ประเภทห้อง และอุปกรณ์ |
| Authentication & Authorization | TU API, RSA-signed JWT, HttpOnly Cookie และ Role-based Access Control |
| Booking Lifecycle | สร้าง แก้ไข ยกเลิก ติดตามสถานะ และตรวจสอบช่วงเวลาจองซ้อน |
| Approval & Facility Management | รองรับ Approval, Room Policies, Room Closures, Fixed/Recurring Schedules และ Exceptions |
| Room Management | จัดการข้อมูลห้อง สถานะห้อง และรูปภาพผ่าน S3 |
| Check-in & No-show | บันทึกการ Check-in, No-show และ Automatic Completion |
| Utilization | มีข้อมูลสถานะและเวลาเข้าใช้งานสำหรับติดตามรายการจอง แต่ยังไม่ใช่ระบบวิเคราะห์ Utilization เชิงลึก |
| Notification / Advanced Analytics | ยังไม่ได้ดำเนินการครบ เป็น Future Work |
| Deployment Automation | ทำซ้ำได้สำหรับ Application Infrastructure บน Stack เดิม และ Local DB Bootstrap |

#### Booking Rules

- ระบบตรวจสอบช่วงเวลาทับซ้อน โดยใช้เงื่อนไข `existing.start_time < requested.end_time` และ `existing.end_time > requested.start_time` สำหรับรายการ `pending` / `approved` ที่เกี่ยวข้อง พร้อมตรวจข้อจำกัดห้องและนโยบายตามขั้นตอนการจอง
- การสร้างรายการจองใช้ Transaction และ Lock เพื่อรักษาความถูกต้องเมื่อมีคำขอพร้อมกัน
- ผู้จองที่ได้รับอนุมัติต้อง Check-in ตั้งแต่เวลาเริ่มจองและก่อนครบช่วงผ่อนผัน 30 นาที ตามเงื่อนไขของ API
- Scheduler ตรวจสอบทุก 1 นาที หากไม่ Check-in จนครบกำหนด จะเปลี่ยน `status` เป็น `no_show` และ `attendance_status` เป็น `NO_SHOW`
- เมื่อรายการที่ Check-in แล้วหมดเวลาจอง Scheduler เปลี่ยน `attendance_status` เป็น `COMPLETED` โดยไม่ต้องกด Check-out (เส้นทาง API `usage/end` เดิมยังคงอยู่เพื่อความเข้ากันได้)
- Automatic Completion ปัจจุบันไม่ได้รับประกันว่าฟิลด์ `actual_usage_end` จะถูกบันทึกในทุกกรณี จึงต้องพิจารณาข้อจำกัดนี้เมื่อนำข้อมูลไปคำนวณ Utilization

### V7 Production Architecture

ระบบใช้ Serverless Application Architecture บน AWS Region `us-east-1` ประกอบด้วย 13 IaC-managed Lambda Functions และ 34 HTTP API Routes ใน V7

```mermaid
flowchart TD
    U[Guest / Student / Employee / Approver / Facility Admin] -->|HTTPS| A[AWS Amplify - HTML CSS JavaScript]
    A -->|/api rewrite| G[API Gateway HTTP API - 34 routes]
    G -->|Protected routes| J[JWT Authorizer]
    G -->|Public / authorized requests| L
    G --> I[Room Image Upload Lambda]
    subgraph VPC[Customer VPC]
        subgraph P[Private subnets - 2]
            L[Room / Booking / Approval / Facility Lambdas]
            H[UserAuth Lambda]
            N[BookingNoShow Lambda]
        end
        subgraph Q[Public subnets]
            R[(Amazon RDS MySQL)]
            NAT[NAT Gateway]
        end
        L --> R
        H --> R
        N --> R
        H --> NAT
    end
    G --> H
    NAT --> T[TU Authentication API]
    NAT --> S[AWS Secrets Manager]
    I --> B[Amazon S3]
    A -->|Presigned image upload| B
    E[EventBridge Scheduler - every minute] --> N
    L -. logs .-> C[Amazon CloudWatch]
    H -. logs .-> C
    N -. logs .-> C
    J -. logs .-> C
```

> แผนภาพแสดง Logical Data Flow แบบย่อ ไม่ใช่ Network Topology ระดับ ENI ทั้งหมด และเส้นจาก Authorizer แสดงการตรวจสอบคำขอ ไม่ใช่การส่ง Business Request ต่อเอง

#### Components

| Layer | Technology & Responsibility |
| --- | --- |
| Frontend | Static HTML, CSS และ JavaScript บน AWS Amplify |
| API | Amazon API Gateway HTTP API, `$default` stage, CORS และ Lambda Request Authorizer |
| Backend | AWS Lambda (Python 3.13, x86_64), PyMySQL, PyJWT, cryptography |
| Data | Amazon RDS MySQL (`db.t4g.micro`, 20 GiB), relational schema |
| Storage | Amazon S3 สำหรับรูปภาพห้องและ Presigned Upload |
| Authentication | TU API, RSA JWT, Secrets Manager, Cookie `session_token` |
| Networking | VPC, Private Subnets, Security Groups, NAT Gateway และ Internet Gateway |
| Automation | AWS SAM, CloudFormation, Docker, PowerShell, Git/GitHub |
| Monitoring | Amazon CloudWatch Logs และ Metrics |
| Scheduled Processing | EventBridge Scheduler สำหรับ No-show และ Automatic Completion |

#### Lambda Modules

| Module | Source folders |
| --- | --- |
| Room Information & Search | `get_rooms`, `get_detail`, `get_room_schedule`, `search_available_rooms` |
| Authentication & Authorization | `cstu-user-auth`, `cstu-jwt-authorizer`, `cstu-room-permission` |
| Booking & Lifecycle | `booking`, `booking_facility_management`, `booking_no_show` |
| Room Management | `manage_room`, `room_configuration`, `room_image_upload` |

Lambda ที่เข้าถึง RDS จำนวน 11 ตัวเชื่อมกับ Customer VPC; JWT Authorizer และ Room Image Upload ไม่จำเป็นต้องอยู่ใน Customer VPC สำหรับ Architecture ปัจจุบัน ส่วน RDS อยู่ใน Public Subnet และจำกัดการเข้าถึงผ่าน Security Group ไม่ใช่ฐานข้อมูลที่เปิดให้ทุก IP เชื่อมต่อ

#### Critical User Journey

1. ผู้ใช้เปิดเว็บไซต์ผ่าน Amplify และเข้าสู่ระบบด้วยบัญชี TU
2. UserAuth ตรวจสอบตัวตนกับ TU API ผ่าน NAT Gateway บันทึก/อ่านข้อมูลผู้ใช้ใน RDS และสร้าง JWT Cookie
3. ผู้ใช้ค้นหาห้องผ่าน API ที่ตรวจสอบ Session และเลือกรายการที่ต้องการ
4. Booking Lambda ตรวจสอบสิทธิ์ Room Policy และ Conflict ภายใน Transaction ก่อนบันทึก
5. ผู้อนุมัติดำเนินการกับรายการที่ต้องได้รับอนุมัติ ผู้จองตรวจสอบสถานะและ Check-in เมื่อถึงเวลา
6. EventBridge Scheduler ตรวจ No-show และ Automatic Completion จากข้อมูลใน RDS

#### V7 Integration & Cutover

- Amplify rewrite `/api/<*>` ชี้ไปยัง SAM-managed HTTP API ที่ `$default` stage โดยไม่เพิ่ม `/v1`
- รองรับทั้ง `GET /rooms/{room_number}/schedule` และ `GET /{room_number}/schedule` ด้วย Handler เดียวกัน
- เพิ่ม JWT Authorizer ให้ `GET /rooms/available`
- เปิด IaC-managed Scheduler `cstu-room-booking-v5-dev-booking-no-show` และปิด Legacy Scheduler `cstu-booking-no-show-every-minute` เพื่อป้องกันการประมวลผลซ้ำ
- เก็บ Legacy API/Resources สำหรับ Rollback โดยไม่รื้อ NAT หรือเปลี่ยน Authentication Architecture ใน Release นี้

### API Overview (V7)

Production frontend ใช้ relative base URL `/api` ผ่าน Amplify rewrite; ตารางด้านล่างแสดง Route ของ HTTP API โดยไม่รวม `/api` prefix

| Method | Route | Access / Purpose |
| --- | --- | --- |
| POST | `/auth/login`, `/auth/logout` | Session management |
| GET | `/rooms`, `/rooms/{room_number}`, `/room-types` | Public room information |
| GET | `/rooms/{room_number}/schedule`, `/{room_number}/schedule` | Public schedule / legacy-compatible alias |
| GET | `/rooms/available` | Authenticated availability search |
| GET | `/me/permissions`, `/rooms/{room_number}/permission` | Authenticated permission check |
| GET | `/bookings/me` | Own booking history |
| POST | `/bookings` | Create booking subject to policy |
| PATCH / DELETE | `/bookings/{booking_id}` | Update / cancel subject to ownership and state |
| POST | `/bookings/{booking_id}/check-in` | Check-in subject to ownership and time |
| GET | `/approvals/pending` | Approver queue |
| POST | `/approvals/{booking_id}/decision` | Approval / rejection |
| GET / POST / PATCH / PUT | Facility / Admin routes | Manage rooms, policies, closures and schedules according to permission |

รายการ Route ทั้งหมดและ Auth Configuration ดูจาก [SAM Template](infrastructure/template.yaml) ซึ่งเป็นแหล่งอ้างอิงหลัก ส่วน `usage/end` เป็น Route เดิมที่ยังคงอยู่ ไม่ใช่ขั้นตอน Check-out ที่ผู้ใช้จำเป็นต้องทำใน Flow ปัจจุบัน

### Testing & Verification

#### Automated & Integration Tests

| Test | Observed result |
| --- | --- |
| Automated configuration/source checks | V5 40/40; V7 42/42 |
| SAM validation / container build | Passed |
| Local DB bootstrap | Passed (13 tables, seed data, selected schema checks) |
| V7 production smoke test before merge | 8/8 expected HTTP statuses |
| Local Mock Authentication & Approval | Login / Permission / Booking / Approval API calls succeeded |
| Booking Lifecycle Scheduler (local fixtures) | 1 No-show + 1 Completion; repeated invocation 0 + 0 |
| Production overdue lifecycle scan | 0 overdue No-show / Completion at observed snapshot |
| Mixed benchmark after optimization | 15,933 requests; 0 observed failures |

Local Mock integration ใช้ฐานข้อมูล Docker และ RSA Key ทดสอบแยกจาก Production พร้อม Local Test Runner ที่ใช้ในรอบทดสอบ ไม่ได้รวม Runner ดังกล่าวเป็นส่วนหนึ่งของ Release Repository และไม่ได้เปิด Mock Login บน AWS

ผลทดสอบเป็นหลักฐานตามกรณีที่ทดสอบ ไม่ได้หมายความว่าครอบคลุมทุก Negative RBAC, Facility Management, Check-in boundary หรือ S3 upload scenario; ควรแนบหลักฐานเพิ่มเติมตามที่ทีมตรวจสอบได้

#### Production Smoke Test (read-only)

```powershell
$WebUrl = "https://main.dwpvz1uwnoah0.amplifyapp.com"
$Date = (Get-Date).AddDays(7).ToString('yyyy-MM-dd')
$Paths = @(
    '/api/rooms', '/api/rooms/106', '/api/room-types',
    "/api/106/schedule?date=$Date",
    "/api/rooms/106/schedule?date=$Date",
    '/api/rooms/available', '/api/bookings/me', '/api/me/permissions'
)
foreach ($Path in $Paths) {
    Write-Host $Path -NoNewline
    curl.exe -s -o NUL -w " -> HTTP %{http_code}`n" "$WebUrl$Path"
}
```

คาดหวัง `200` สำหรับ 5 Public APIs และ `401` สำหรับ 3 Protected APIs ที่ไม่มี Session จากนั้นตรวจ Login, Room Search, My Bookings และ Logout ด้วยบัญชีที่ได้รับอนุญาต โดยไม่จำเป็นต้องสร้าง Booking เพิ่มบน Production


### Security, Reliability & Well-Architected

- ตรวจ JWT ผ่าน RSA Public Key และ Lambda Authorizer; Session Token อยู่ใน HttpOnly Cookie และใช้ Secure Cookie ในการ Login จริง
- ตรวจสิทธิ์และ Room Policy ใน Backend; ไม่ใช้ข้อมูลสิทธิ์ที่ผู้ใช้ส่งมาจาก Frontend เป็นแหล่งอ้างอิงหลัก
- จัดเก็บ Secrets แยกจาก Source Code, จำกัด IAM ตามหน้าที่ และจำกัด RDS Ingress ด้วย Security Groups
- Mock Login ปิดบน Production; Local Testing ต้องใช้ข้อมูลและ Signing Key สำหรับทดสอบโดยเฉพาะ
- Transaction/Lock และ bounded deadlock retry รักษาความถูกต้องของ Booking; Scheduler มี conditional state update และทดสอบการเรียกซ้ำแล้ว
- ใช้ CloudWatch สำหรับวิเคราะห์ Latency, Errors, DB metrics และตรวจสอบ Deployment
- Logout ล้าง Session Cookie ฝั่ง Browser; ไม่ควรตีความว่า JWT ที่ออกไปก่อนหน้าถูก revoke ทันทีทุกกรณี

#### Well-Architected Considerations

| Pillar | Applied approach |
| --- | --- |
| Operational Excellence | Version control, SAM, repeatable build/preview, deployment evidence |
| Security | JWT, RBAC, IAM, Secrets Manager, network restrictions |
| Reliability | Transaction, retry, conditional updates, legacy rollback plan |
| Performance Efficiency | Benchmark, timing logs, connection reuse |
| Cost Optimization | Resource inventory, cleanup, existing resource sizing |
| Sustainability | ลดทรัพยากรที่ไม่ใช้งานและเวลาประมวลผล เป็นแนวทาง ไม่ใช่ผลวัดพลังงาน |

### Final Release & Evidence

| Item | Result |
| --- | --- |
| PR | [#63 — V7 Integration](https://github.com/natcha6709650011/cs361-term-project/pull/63) |
| Merge commit | [`bd06b48`](https://github.com/natcha6709650011/cs361-term-project/commit/bd06b48) |
| Release tag | [`v7-integration`](https://github.com/natcha6709650011/cs361-term-project/tree/v7-integration) |
| Automated tests | 42/42 passed |
| Production smoke tests before merge | 8/8 expected HTTP statuses |
| Infrastructure | 13 Lambda Functions, 34 API Routes, Stack UPDATE_COMPLETE ณ เวลาตรวจสอบ |
| Mock Login | false บน Production |
| Scheduler | V4 DISABLED / V7 ENABLED |

หลักฐาน Build และผลทดสอบหลัง Merge ให้ตรวจจาก Amplify Job และหลักฐานการทดสอบล่าสุดของทีม; ไม่ใช้ผล Smoke Test ก่อน Merge เป็นหลักฐานแทนทุกกรณีหลัง Merge

---

## Repository Structure

```text
cs361-term-project/
├── index.html, login.html, ...    # Static frontend
├── *.js, *.css                    # UI, API client, authentication & booking
├── assets/                        # Frontend assets
├── components/                    # Shared frontend components
├── dev-server.js                  # Local frontend server / AWS API proxy
├── lambda/                        # Lambda function source folders
├── pymysql-layer/                 # Shared PyMySQL Lambda layer
├── database/
│   ├── bootstrap-local.sql        # Isolated local schema and seed data
│   ├── check-live-schema.sql      # Schema inspection
│   └── *.sql                     # Schema and migration scripts
├── infrastructure/
│   ├── template.yaml              # AWS SAM Infrastructure as Code
│   └── samconfig.toml             # Deployment configuration
├── scripts/
│   ├── deploy.ps1                 # Test / validate / build / preview
│   └── test-db-bootstrap.ps1      # Temporary Docker MySQL bootstrap test
├── tests/                         # Automated configuration/source checks
├── locustfile_v6.py               # Performance benchmark
├── docs/deployment.md             # Earlier deployment guide
└── README.md
```

---

## Getting Started

### Prerequisites

- Git และ Node.js สำหรับรัน Local Frontend
- Python 3 (Lambda runtime ใช้ Python 3.13)
- Windows PowerShell, AWS CLI v2, AWS SAM CLI และ Docker Desktop สำหรับ Automation
- AWS Account/Profile ที่ได้รับสิทธิ์จากทีม เฉพาะผู้ดูแล Deployment
- เปิด Docker Desktop ก่อนรัน SAM Build หรือ Database Bootstrap

### 1. Clone Repository

```powershell
git clone https://github.com/natcha6709650011/cs361-term-project.git
cd cs361-term-project
git switch main
```

หากต้องการตรวจ Source Code ณ Release V7 โดยไม่แก้ Branch ปัจจุบัน ให้ใช้ `git switch --detach v7-integration` ในสำเนา Repository แยกต่างหาก

### 2. Run Local Frontend

```powershell
$env:CS361_API_VERSION = "v6"
node dev-server.js
```

เปิด <http://127.0.0.1:5501/login.html> หรือ <http://127.0.0.1:5501/> แล้วใช้บัญชี TU ที่ได้รับอนุญาต

> ค่า `v6` เป็นชื่อ selector ในโค้ด Local Proxy สำหรับ SAM backend ที่ใช้งานใน V7 ด้วย ส่วนค่าเริ่มต้น `v4` ใช้ Legacy API จึงควรกำหนด `v6` อย่างชัดเจนเมื่อทดสอบ Release นี้
>
> Local Frontend proxy ยังส่งคำขอไปยัง AWS จริง ไม่ใช่ระบบ Sandbox หรือฐานข้อมูล Local; หลีกเลี่ยงการสร้างข้อมูลทดสอบโดยไม่ได้รับอนุญาต ปิด Mock Login บน Production และไม่ควรเปิดเพื่อทดสอบบัญชีผู้ดูแล


สำหรับ Local Database Bootstrap และ Deployment ให้ดูขั้นตอนใน [V5](#v5--infrastructure--deployment-automation) ส่วน Load Test ให้ดู [V6](#v6--performance--cost-optimization) ก่อนดำเนินการ

---

## Engineering Workflow & Evidence

ทีมพัฒนาแยก Branch ตาม Feature/Version ตรวจสอบและทดสอบก่อน Pull Request แล้วรวมเข้าสู่ `main` ผ่าน GitHub การ Deploy Infrastructure ควบคุมโดยผู้ดูแลทีม ไม่ใช่การ Deploy Backend อัตโนมัติทุกครั้งที่ Merge; Amplify มี Frontend Build Workflow แยกต่างหาก

| Version | Pull request / implementation |
| --- | --- |
| V5 Infrastructure setup | [PR #60](https://github.com/natcha6709650011/cs361-term-project/pull/60) |
| V5 Automation completion | [PR #61](https://github.com/natcha6709650011/cs361-term-project/pull/61) |
| V6 Performance & Cost | [PR #62](https://github.com/natcha6709650011/cs361-term-project/pull/62), [Connection Reuse](https://github.com/natcha6709650011/cs361-term-project/commit/6c0d87d), [Deadlock Retry](https://github.com/natcha6709650011/cs361-term-project/commit/57a4775) |
| V7 Integration | [PR #63](https://github.com/natcha6709650011/cs361-term-project/pull/63), [API Compatibility](https://github.com/natcha6709650011/cs361-term-project/commit/97cc202), [Scheduler](https://github.com/natcha6709650011/cs361-term-project/commit/c1a8fca) |

หลักฐานเพิ่มเติม ได้แก่ Deployment Logs, Locust Reports, CloudWatch Metrics, Database Checks, Cost Explorer, Cutover Verification และผลทดสอบผู้ใช้จริง ซึ่งเก็บใน Evidence Pack / Final Report ของทีม ให้ใช้ Evidence Index ในรายงานสำหรับ URL ของไฟล์หลักฐาน และตรวจสิทธิ์การเข้าถึงก่อนส่งงาน

---

## Limitations & Future Work

- ลดต้นทุน NAT Gateway ด้วยการแยก UserAuth และ Internal DB Lambda หากผ่านการตรวจ TU API, IAM, latency, dependencies และ rollback testing
- เพิ่ม IaC สำหรับทรัพยากรที่ยังต้องเตรียมด้วยมือ พร้อมแยก Test/Staging และ Production ให้ชัดเจน
- เพิ่ม Notification สำหรับผู้อนุมัติและผู้จองตาม Feedback จากผู้ใช้จริง
- เพิ่ม Utilization Analytics พร้อมปรับความครบถ้วนของข้อมูล Actual Usage และทดสอบความถูกต้องของสถิติ
- เพิ่ม automated runtime/integration tests โดยเฉพาะ Negative RBAC, concurrency boundaries, Check-in timing และ image upload
- เพิ่มการทดสอบ failure cases และปรับ lifecycle/retention ของ Logs, Lambda Layers และ Legacy Resources หลังหมดความจำเป็นสำหรับ Rollback
- พิจารณา Session Revocation, Logging Minimization และการจัดการ Secrets/Keys ระยะยาว


---
Test Username
อาจารย์/เจ้าหน้าที่ username: employee002 password: Employee@123 
เจ้าหน้าที่สถานที่ username: staff002 password: Staff@123 
อาจารย์ผู้อนุมัติ username: teacher002 password: Teacher@123
นักศึกษาปริญญาตรี สามารถใช้รหัส tu login
**CS361 Cloud-Based Software Architecting — Faculty of Science and Technology, Thammasat University**
