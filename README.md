# 🕵️‍♂️ Assassins – Anonymous Drug Reporting System

### A decentralized and anonymous platform to report drug-related incidents securely and get rewarded for verified reports.

---

## 🚀 Overview

**Assassins** is a dual-application system that enables users to **anonymously report drug-related activities** while ensuring **data privacy, transparency, and trust** using **blockchain and Supabase**.

The platform has two main components:

1. **Flutter Mobile Application** – User-facing reporting app.
2. **React Admin Panel** – For report verification and reward distribution.

---

## 📱 Main Application (Flutter)

The **Flutter-based mobile application** allows users to **submit anonymous reports** of drug-related incidents.
All reports are sent to **Supabase**, where authorities can review them.

### 🔐 Privacy & Security

* Reports are **completely anonymous**.
* No personal data is shared — only a **system-generated User ID** and **wallet address** are stored.
* **KYC verification** ensures each user is unique, preventing duplicate accounts.

### 🧾 Report Details

Users can submit:

* **Title** – Short headline of the report
* **Date** – Date of the incident
* **Summary** – Description of the incident
* **Image** – Optional image evidence

All submitted data is securely stored in the **Supabase Database**.

---

## 🖥️ Admin Panel (React)

The **Admin Panel** is built with **React** to manage and verify reports.

### ⚙️ Features

* View all submitted reports from the Flutter app.
* Verify authenticity and approve or reject reports.
* Upon verification, **trigger blockchain-based rewards** for the reporting user.

### 🧩 Tech Stack

* **React** (Frontend)
* **Supabase** (Database & Authentication)
* **Ganache Blockchain** (Reward Smart Contracts)
* **Web3.js / Ethers.js** for blockchain interactions

---

## 💰 Reward Mechanism (Ganache Blockchain)

Once a report is verified:

* The reporter’s **wallet address** is rewarded using **smart contracts** deployed on the **Ganache blockchain**.
* This ensures transparency and immutable proof of reward distribution.

---

## 🧠 Architecture Overview

```
Flutter App → Supabase → React Admin Panel → Ganache Blockchain
       ↓                         ↓                     ↓
  Report Data              Verify Reports         Distribute Rewards
```

---

## 🧰 Tech Stack Summary

| Component          | Technology          |
| ------------------ | ------------------- |
| Mobile App         | Flutter             |
| Backend / Database | Supabase            |
| Admin Dashboard    | React               |
| Blockchain         | Ganache             |
| Web3 Library       | Web3.js / Ethers.js |
| Authentication     | KYC + Supabase Auth |

---

## 🛠️ Setup Instructions

### 1. Clone the Repository

```bash
git clone https://github.com/<your-username>/Assassins.git
cd Assassins
```

### 2. Flutter App Setup

```bash
cd flutter_app
flutter pub get
flutter run
```

### 3. React Admin Panel Setup

```bash
cd admin_panel
npm install
npm start
```

### 4. Ganache Blockchain Setup

* Run Ganache locally.
* Deploy smart contracts using Truffle or Hardhat.
* Update contract addresses in the React and Flutter apps.

---

## 🧾 Environment Variables

Create a `.env` file in both `flutter_app` and `admin_panel` directories.

### For Flutter:

```
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_supabase_anon_key
```

### For React:

```
REACT_APP_SUPABASE_URL=your_supabase_url
REACT_APP_SUPABASE_KEY=your_supabase_key
REACT_APP_CONTRACT_ADDRESS=your_smart_contract_address
```

---

## 🏆 Team

**Team Name:** Assassins
**Project:** Anti-Drug Reporting Platform
**Theme:** Cyber Crime Prevention

---
