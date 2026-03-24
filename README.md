# 📟 Optfey Terminal POS

A high-performance, terminal-inspired Point of Sale (POS) system built with **Flutter**. Designed for speed, reliability, and a professional aesthetic, optimized for retail environments.

---

## 🚀 Key Features

* **Terminal-Style UI**: A sleek, keyboard-optimized interface using custom glassmorphism and modern design patterns.
* **Offline-First Architecture**: Fully powered by **Hive** for lightning-fast local storage, ensuring the POS works without an internet connection.
* **Order Synchronization**: Integrated `order_sync_service` that handles background data persistence and cloud updates.
* **Advanced Order Management**: Dedicated modules for "Hold Orders" (parking sales) and "Recent Orders" tracking.
* **Comprehensive Reporting**: Built-in sales analytics and report generation screens.

---

## 🛠️ Technical Stack

* **Framework**: [Flutter](https://flutter.dev) (Multi-platform: Windows, Android, iOS, macOS, Linux)
* **Local Database**: [Hive](https://pub.dev/packages/hive) (NoSQL local persistence)
* **Architecture**: Service-based repository pattern for data integrity.
* **Assets**: Custom branding with integrated splash and app icons.

---

## 📁 Project Structure

```text
lib/
├── models/         # Cart, Product, and POS Controller logic
├── services/       # Hive local storage & Order Sync services
├── widgets/        # Terminal-style UI components & Floating menus
└── models/Screens/ # Dashboard, Reports, Login, and POS flows
