# 💎 Jewellery Workshop Management App

Flutter + Express.js + MySQL  
Full CRUD for all 9 tables from your schema.

---

## 📁 Project Structure

```
jewellery_app/
├── backend/                  ← Express.js API
│   ├── server.js
│   ├── config/
│   │   ├── db.js
│   │   └── schema.sql        ← Run this first in MySQL
│   ├── helpers/
│   │   └── crudFactory.js    ← Generic CRUD router
│   ├── package.json
│   └── .env.example
│
└── flutter_app/              ← Flutter mobile app
    ├── lib/
    │   ├── main.dart
    │   ├── core/constants.dart
    │   ├── services/api_service.dart
    │   ├── widgets/common_widgets.dart
    │   └── screens/
    │       ├── home_screen.dart
    │       ├── bags_screen.dart
    │       ├── diamonds_screen.dart
    │       ├── process_screen.dart   ← Repairing/Filling/Polishing/Setting
    │       └── simple_list_screen.dart ← Emp/Client/Products
    └── pubspec.yaml
```

---

## 🗄️ Step 1 — Set up MySQL

Open MySQL Workbench or terminal and run:

```sql
source /path/to/backend/schema.sql
```

This creates `jewellery_db` with all 9 tables + sample data.

---

## 🚀 Step 2 — Run the Backend

```bash
cd backend
cp .env.example .env
# Edit .env → set DB_PASSWORD to your MySQL password

npm install
npm run dev          # uses nodemon for hot reload
# OR
npm start            # production
```

Server runs at **http://localhost:3000**

### API Endpoints (all support GET / POST / PUT / DELETE)
| Table      | Endpoint              |
|------------|-----------------------|
| Bags       | /api/bags             |
| Diamonds   | /api/diamonds         |
| Repairing  | /api/repairing        |
| Filling    | /api/filling          |
| Polishing  | /api/polishing        |
| Setting    | /api/setting          |
| Employees  | /api/emp              |
| Clients    | /api/client           |
| Products   | /api/products         |

---

## 📱 Step 3 — Run the Flutter App

### Update the base URL in `lib/core/constants.dart`:

```dart
// Android emulator → keep as is:
static const String baseUrl = 'http://10.0.2.2:3000/api';

// iOS Simulator:
static const String baseUrl = 'http://localhost:3000/api';

// Real device (use your PC's LAN IP):
static const String baseUrl = 'http://192.168.1.XX:3000/api';
```

```bash
cd flutter_app
flutter pub get
flutter run
```

---

## 📋 Tables & Fields

| Table     | Fields |
|-----------|--------|
| bags      | p_no, cl_id, karat, colour, size, item_name |
| emp       | name |
| client    | name |
| products  | name |
| diamonds  | packet_no, pcs, weight, bag_id |
| repairing | bag_id, emp_id, issue, return, date |
| filling   | date, issue, return, emp_id, bag_id |
| polishing | date, issue, return, is_ppol, bag_id, emp_id |
| setting   | bag_id, emp_id, issue, return, loss, date |

---

## ✨ Features

- ✅ Full CRUD for all 9 tables
- ✅ Dropdown selectors for Bag & Employee foreign keys
- ✅ Date picker for all process screens
- ✅ Pull-to-refresh on all list screens
- ✅ Confirmation dialog before delete
- ✅ Success/error snackbars
- ✅ Beautiful purple/gold jewellery-themed UI
- ✅ Works on Android emulator & real device
