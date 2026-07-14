# 💊 MediCare+

A full-stack healthcare monitoring system built using **Flutter + Firebase**, designed to help patients manage medicines while allowing caregivers and doctors to monitor adherence in real time.

---

## 🚀 Project Overview

**MediCare+** is a real-time medicine tracking system that enables:

- 🧑‍⚕️ Doctors to monitor patients  
- 👨‍👩‍👧 Caregivers to receive updates  
- 🧑 Patients to log medicine intake  
- 📊 Admin dashboard for management and data export  

The system ensures proper medicine adherence and real-time monitoring using Firebase services.

---

## 🏗️ Tech Stack

### 📱 Mobile App

| Technology | Purpose |
|------------|----------|
| Flutter | Cross-platform mobile development |
| Clean Architecture (In Progress) | Scalable project structure |
| Firebase Authentication | User login & role management |
| Cloud Firestore | Real-time database |

---

### 🌐 Web Dashboard

| Technology | Purpose |
|------------|----------|
| HTML | Structure |
| CSS | Styling |
| JavaScript | Logic |
| Firebase SDK | Backend integration |

---

### 🔥 Backend (BaaS)

- Firebase Authentication  
- Cloud Firestore  
- Firebase Cloud Messaging  

---

## 👥 User Roles

### 1️⃣ Patient
- Register / Login  
- View prescribed medicines  
- Log medicine intake  
- View medicine history  
- Trigger updates to caregivers  

---

### 2️⃣ Caregiver
- Linked to a patient  
- Gets updates on patient activity

---

### 3️⃣ Doctor
- Web dashboard access  
- Add new patients  
- Monitor medicine logs  
- Manage prescriptions  
- Export reports  

---

## 🗂️ Firestore Database Structure

```
users/
   uid/
      name
      email
      role (patient/doctor/caregiver)
      hospital (if doctor)
      registrationNumber (if doctor)
      createdAt

patients/
   patientId/
      doctorId
      caregiverId
      medicines/
         medicineId/
            name
            dosage
            frequency
      logs/
         logId/
            medicineId
            takenAt
            status
```

---

## 🔔 Notification System

### ✅ Real-Time Updates
- Firestore listeners trigger instant UI updates.

### 📲 Caregiver Alerts
When a patient logs a dose:
1. Firestore document updates  
2. Caregiver receives:
   - Local notification  
   - OR Push notification via FCM  

---

### 💰 Plan Requirements

| Feature | Firebase Spark Plan |
|----------|--------------------|
| Authentication | ✅ Supported |
| Firestore | ✅ Supported |
| Real-time updates | ✅ Supported |

Basic functionality works on the **Firebase Free (Spark) Plan**.

---


## 🧱 Architecture (Flutter App)

### Current Architecture
- BLoC Pattern  
- Feature-based folder structure  

### Layer Separation
- 📂 Data Layer  
- 📂 Domain Layer  
- 📂 Presentation Layer  

### Refactoring Toward Clean Architecture
- Repository Pattern  
- UseCases  
- Dependency Injection  

---

## 🔐 Authentication Flow

- Firebase Email/Password Login  
- Role-based routing  
- Secure Firestore rules  
- Doctor accounts managed via Admin Dashboard  

---

## 📸 Application Flow

### 🧑 Patient Flow
1. Login  
2. View medicine schedule  
3. Mark dose as taken  
4. Log stored in Firestore  
5. Caregiver notified  

---

### 🧑‍⚕️ Doctor Flow
1. Login via dashboard  
2. View assigned patients  
3. Monitor logs  
4. Export reports  

---

## 🛠️ Installation Guide

### 📱 Flutter App

```bash
git clone <repo-url>
cd medicine_app
flutter pub get
flutter run
```

### ⚠️ Important Setup
- Add your `google-services.json`
- Configure Firebase project
- Enable Authentication + Firestore in Firebase Console

---

### 🌐 Web Dashboard

Simply open:

```
index.html
```

Make sure your Firebase configuration is updated inside:

```
firebase-config.js
```

---

## 🔒 Firestore Security Rules (Concept)

- Users can only access their own data  
- Doctors can access assigned patients  
- Caregivers can read logs but cannot modify prescriptions  

---

## 🎯 Future Improvements

- 🤖 AI-based missed dose prediction  
- 📄 Doctor prescription upload (PDF support)  
- 👥 Multi-patient caregiver support  
- 📊 Analytics dashboard  
- 📩 SMS fallback notifications  
- 🏗️ Complete Clean Architecture migration  
- ☁️ Azure hosting (if backend migrated later)  

---

## 🧠 Learning Outcomes

- Real-time database design  
- Role-based access control  
- Firebase Authentication  
- Notification architecture  
- Clean Architecture implementation  
- Excel export logic  
- Debugging production build issues (R8, minifyReleaseWithR8)  

---

## 📌 Project Status

| Module | Status |
|--------|--------|
| Core Features | ✅ Implemented |
| Notification System | ✅ Working |
| PDF Export | ✅ Working |
| Clean Architecture Refactor | 🚧 In Progress |
| Advanced Analytics | 🔜 Planned |

---

> 🚀 MediCare+ aims to improve medicine adherence and patient monitoring through real-time digital healthcare solutions.


## 👩‍💻 Author

**Rachana Hegde**
🔗 GitHub: [https://github.com/Rachana-Hegde](https://github.com/Rachana-Hegde)
