# 🏥 FAMILY GENERAL HOSPITAL DATABASE MANAGEMENT SYSTEM

![SQL Server](https://img.shields.io/badge/Database-Microsoft%20SQL%20Server-CC2927?style=for-the-badge&logo=microsoft-sql-server&logoColor=white)
![Normalization](https://img.shields.io/badge/Normalization-3NF%20%2F%20BCNF-success?style=for-the-badge)
![Course](https://img.shields.io/badge/Course-Database%20Systems%20(MIS2001)-blue?style=for-the-badge)

## 📖 1. Project Overview
This database project for the **Database Systems (MIS2001_51K14)** course focuses on business requirement analysis, conceptual/logical modeling, and relational database normalization for **Family General Hospital** (*Bệnh viện Đa khoa Gia Đình* – 73 Nguyen Huu Tho St., Hoa Cuong Ward, Da Nang City, Vietnam)[cite: 2].

The system provides an end-to-end data management solution covering patient admission, medical staff hierarchy, clinical service orders, disease diagnosis standardized under **ICD-10**, drug/medical supply prescriptions, and multi-tier hospital fee settlement (**Health Insurance Co-payment**, **On-demand Services**, and **Out-of-pocket Fees**)[cite: 2].

---

## 👥 2. Project Team (Group 2)
* **Instructor:** M.Sc. Nguyen Van Chuc[cite: 2]
* **Institution:** University of Economics – The University of Danang (DUE)[cite: 2]

| No. | Student ID | Full Name | Role & Key Responsibilities | Contribution |
| :-: | :--- | :--- | :--- | :-: |
| 1 | `251121514138` | **Nguyen Van Vinh** *(Team Leader)* | ERD & RDM Design, Normalization, DDL/DML/Index Scripting, Report Compilation[cite: 2] | 20%[cite: 2] |
| 2 | `251121514120` | **Hoang Ngoc Linh** | Business Rules, Normalization, DQL Queries, Report Review[cite: 2] | 20%[cite: 2] |
| 3 | `251121514110` | **Pham Nhat Ha** | Relationships & Cardinalities, Data Dictionary, DQL Queries, View Design[cite: 2] | 20%[cite: 2] |
| 4 | `251121514134` | **Phan Nhat Dai Trang** | Business Context & ERD, Normalization Proofs, Data Dictionary, DML Scripting[cite: 2] | 20%[cite: 2] |
| 5 | `251121514130` | **Nguyen Thi Diem Quynh** | Business Rules, Normalization, Data Dictionary, DQL Queries[cite: 2] | 20%[cite: 2] |

---

## 🗂️ 3. Repository Structure

* `docs/NHOM2_QUANLYPHONGKHAM.docx` — Full project documentation (Business Rules, ERD, RDM, 3NF/BCNF Normalization, Data Dictionary)[cite: 2]
* `sql/NHOM2_QUANLYPHONGKHAM.sql` — Complete T-SQL source script (DDL, DML, DQL, VIEW, INDEX)[cite: 3]
* `backup/QUANLY_PHONGKHAM.bak` — SQL Server database backup file[cite: 4]
* `README.md` — Project overview and setup guide

---

## 🏗️ 4. Database Architecture
The database schema comprises **11 relational tables**, fully normalized to **3NF and BCNF**[cite: 2]:

1. **`CHUC_VU`**: Catalog of medical and administrative roles (Head of Department, Attending Physician, Surgeon, Nurse, Cashier, Pharmacist, etc.)[cite: 2, 3].
2. **`NHAN_VIEN`**: Healthcare staff records featuring a recursive management hierarchy (`MaNV_QL`)[cite: 2, 3].
3. **`BENH_NHAN`**: Patient demographic profiles and Health Insurance (BHYT) card information[cite: 2, 3].
4. **`NGUOI_NHA`**: Weak entity storing emergency contact details of patients' relatives[cite: 2, 3].
5. **`BENH`**: Standardized disease catalog compliant with **ICD-10** classification codes[cite: 2, 3].
6. **`DICH_VU`**: Clinical and paraclinical service catalog (Ultrasound, Surgery, Procedures, Inpatient Beds, etc.)[cite: 2, 3].
7. **`THUOC_VTYT`**: Catalog of pharmaceuticals and consumable medical supplies[cite: 2, 3].
8. **`PHIEU_KHAM`**: Medical examination/treatment records, tracking advance deposits and assigned cashiers[cite: 2, 3].
9. **`CHAN_DOAN`**: Physician diagnosis records (Primary Disease / Comorbidities) per medical encounter[cite: 2, 3].
10. **`CHI_TIET_DV`**: Line-item details of clinical services performed under specific payment tiers (`BHYT`, `Thu phí`, `Dịch vụ`)[cite: 2, 3].
11. **`DON_THUOC`**: Prescription details including dosage, administration instructions, and insurance coverage rates[cite: 2, 3].

### Database Views & Indexing:
* **3 Security & Reporting Views (`VIEW`):**
  * `VW_PHIEUKHAM_THANHTOAN`: Automatically aggregates total hospital charges, insurance payouts, patient co-payments, and final settlement status (additional payment required vs. refund)[cite: 2, 3].
  * `VW_NHANVIEN_CONGKHAI`: Masks sensitive personal data (date of birth, phone number) for internal directory lookups[cite: 2, 3].
  * `VW_CHANDOAN_BENHNHAN`: Provides quick retrieval of patient medical and diagnostic history[cite: 2, 3].
* **Performance Indexes (`INDEX`):** Accelerates query execution via `IDX_TenBenh` on `BENH` and `IDX_MaBN` on `PHIEU_KHAM`[cite: 2, 3].

---

## 🚀 5. Getting Started & Installation

### Prerequisites
* **DBMS:** Microsoft SQL Server (2019 or later)[cite: 4]
* **Management Tool:** SQL Server Management Studio (SSMS) or Azure Data Studio

### Option 1: Execute via T-SQL Script (Recommended)
1. Launch **SSMS** and connect to your SQL Server instance.
2. Open `sql/NHOM2_QUANLYPHONGKHAM.sql` (`Ctrl + O`)[cite: 3].
3. Highlight and execute (`F5`) each section sequentially:
   * **DDL Section:** Creates the `QUANLY_PHONGKHAM` database and all 11 tables with integrity constraints[cite: 3].
   * **DML Section:** Populates sample records and executes sample `UPDATE` / `DELETE` transactions[cite: 3].
   * **DQL, VIEW & INDEX Section:** Runs 12 analytical business queries and creates the database views and indexes[cite: 3].

### Option 2: Restore from Backup File (`.bak`)
1. Open **SSMS**, right-click **Databases** in Object Explorer ➔ select **Restore Database...**
2. Under **Source**, choose **Device** ➔ click `...` ➔ **Add** ➔ browse to `backup/QUANLY_PHONGKHAM.bak`[cite: 4].
3. Click **OK** to restore the complete database schema and pre-loaded dataset.