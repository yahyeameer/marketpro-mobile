<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.11+-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-3.11+-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart"/>
  <img src="https://img.shields.io/badge/Supabase-Realtime-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white" alt="Supabase"/>
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-blueviolet?style=for-the-badge" alt="Platform"/>
  <img src="https://img.shields.io/badge/License-Private-red?style=for-the-badge" alt="License"/>
</p>

<h1 align="center">
  🚀 MarketPro Mobile
</h1>

<h3 align="center">
  <em>The Field Sales Tracker That Moves As Fast As Your Team</em>
</h3>

<p align="center">
  A high-fidelity, mobile-first Flutter application for real-time field visit tracking, sales recording, and live performance analytics — powered by the same Supabase backend as the MarketPro Web Dashboard.
</p>

---

## ✨ Overview

**MarketPro Mobile** empowers your field staff to capture visits, record sales, and monitor performance from anywhere — instantly synced across web and mobile in real-time.

Built with the **Ethereal Engine** design system, every pixel is crafted for premium aesthetics: glassmorphism effects, neon gradient accents, shimmer loading states, and buttery-smooth staggered animations.

```
  ┌─────────────────────────────────────────────────┐
  │           🌐  MarketPro Ecosystem               │
  │                                                 │
  │   ┌──────────┐    Supabase     ┌──────────┐    │
  │   │   Web    │◄──── Real ────►│  Mobile   │    │
  │   │Dashboard │     Time       │   App     │    │
  │   │(Next.js) │    Sync ⚡     │ (Flutter) │    │
  │   └──────────┘                └──────────┘    │
  │                    │                           │
  │              ┌─────┴─────┐                     │
  │              │ Supabase  │                     │
  │              │ PostgreSQL│                     │
  │              │  + Auth   │                     │
  │              └───────────┘                     │
  └─────────────────────────────────────────────────┘
```

---

## 🎯 Key Features

### 📍 Field Visit Tracking
| Feature | Description |
|---------|-------------|
| **Company Logging** | Record company name, contact person, phone & email |
| **Status Tagging** | Categorize visits as `Interested`, `Not Interested`, or `Follow Up` |
| **Date Selection** | Intuitive date picker for precise visit scheduling |
| **Notes** | Free-text notes for each visit to capture context |
| **Real-time Stream** | Live updates via Supabase `.stream()` — no manual refresh needed |

### 💰 Sales Recording
| Feature | Description |
|---------|-------------|
| **Customer Tracking** | Log customer name and service provided |
| **Revenue Capture** | Record exact transaction amounts |
| **Date Stamping** | Automatic and manual sale date tracking |
| **Instant Sync** | Sales appear on the web dashboard within milliseconds |

### 📊 Performance Analytics
- **Total Visits** — Live count of all recorded field visits
- **Total Sales** — Real-time tally of closed deals
- **Total Revenue** — Aggregated earnings with dynamic progress bars
- **Weekly Activity** — Visual bar chart of daily activity

### 🎨 Design System — *Ethereal Engine*
- 🌑 **Dark & Light Mode** — Dynamic theme switching via Riverpod
- 🔮 **Glassmorphism** — Frosted-glass AppBars and input containers
- ✨ **Shimmer Loaders** — Skeleton placeholders during data fetch
- 🎭 **Staggered Animations** — Cascading slide + fade list entries
- 💎 **Neon Gradients** — Primary-to-cyan gradient accents throughout
- 📳 **Haptic Feedback** — Tactile response on all interactive elements

---

## 🏗️ Architecture

```
lib/
├── main.dart                 # App entry, routing, theme providers
├── config.dart               # Supabase URL & anon key
├── theme.dart                # Ethereal Engine design tokens
│
└── screens/
    ├── splash_screen.dart    # Auth check → route to login or home
    ├── login_screen.dart     # Email/password authentication
    ├── home_screen.dart      # Navigation hub (Visits · Sales · Stats · Profile)
    │
    ├── field_visits_screen.dart   # Real-time visit list with stream
    ├── new_visit_screen.dart      # Create visit form (glassmorphism)
    ├── visit_detail_screen.dart   # Visit info cards
    │
    ├── sales_list_screen.dart     # Real-time sales list with stream
    ├── new_sale_screen.dart       # Create sale form (glassmorphism)
    ├── sale_detail_screen.dart    # Sale transaction details
    │
    ├── stats_screen.dart          # Performance cards + bar chart
    ├── report_screen.dart         # Dashboard overview with animations
    └── profile_screen.dart        # User info, settings, sign out
```

---

## 🗄️ Database Schema

The mobile app connects to the **exact same Supabase PostgreSQL database** as the web dashboard:

```sql
┌──────────────────────────────────────────────┐
│                  public.users                │
├──────────────┬───────────────────────────────┤
│ id           │ uuid (PK, FK → auth.users)    │
│ name         │ text                          │
│ email        │ text                          │
│ role         │ user_role (admin | manager)   │
│ created_at   │ timestamptz                   │
└──────────────┴───────────────────────────────┘

┌──────────────────────────────────────────────┐
│              public.field_visits             │
├──────────────┬───────────────────────────────┤
│ id           │ uuid (PK, auto-generated)     │
│ user_id      │ uuid (FK → users.id)          │
│ company      │ text                          │
│ contact      │ text                          │
│ phone        │ text (nullable)               │
│ email        │ text (nullable)               │
│ visit_date   │ timestamptz                   │
│ status       │ interested | not_interested   │
│              │ | follow_up                   │
│ notes        │ text (nullable)               │
│ created_at   │ timestamptz                   │
└──────────────┴───────────────────────────────┘

┌──────────────────────────────────────────────┐
│                public.sales                  │
├──────────────┬───────────────────────────────┤
│ id           │ uuid (PK, auto-generated)     │
│ user_id      │ uuid (FK → users.id)          │
│ customer     │ text                          │
│ service      │ text                          │
│ price        │ numeric                       │
│ sale_date    │ timestamptz                   │
│ created_at   │ timestamptz                   │
└──────────────┴───────────────────────────────┘
```

> **Row Level Security (RLS)** is enabled on all tables — users can only access their own data.

---

## ⚡ Real-Time Sync

MarketPro Mobile uses **Supabase Realtime** streams for instant data synchronization:

```dart
// Data updates appear instantly — no polling, no manual refresh
Supabase.instance.client
    .from('field_visits')
    .stream(primaryKey: ['id'])
    .eq('user_id', user.id)
    .order('visit_date', ascending: false);
```

| Action | Behavior |
|--------|----------|
| Add a visit on **mobile** | ⚡ Instantly appears on the **web dashboard** |
| Add a sale on **web** | ⚡ Instantly slides into the **mobile app** list |
| Update status on **web** | ⚡ Pill badge updates live on **mobile** |

---

## 🚀 Getting Started

### Prerequisites

| Tool | Version |
|------|---------|
| Flutter SDK | ≥ 3.11.5 |
| Dart SDK | ≥ 3.11.5 |
| Supabase Account | [supabase.com](https://supabase.com) |

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/your-org/marketpro-mobile.git
cd marketpro-mobile

# 2. Install dependencies
flutter pub get

# 3. Configure Supabase credentials
# Edit lib/config.dart with your project URL and anon key

# 4. Run the app
flutter run
```

### Configuration

Update `lib/config.dart` with your Supabase project credentials:

```dart
class AppConfig {
  static const String supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
  static const String supabaseAnonKey = 'YOUR_ANON_KEY';
}
```

---

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `supabase_flutter` | Supabase client with auth & realtime |
| `go_router` | Declarative URL-based routing |
| `flutter_riverpod` | Reactive state management |
| `google_fonts` | Premium typography (Inter, Outfit) |
| `shimmer` | Skeleton loading animations |
| `flutter_staggered_animations` | Cascading list entrance effects |
| `shared_preferences` | Local settings persistence |
| `flutter_svg` | SVG asset rendering |

---

## 🧭 Navigation Flow

```
                    ┌─────────┐
                    │  Splash │
                    │ Screen  │
                    └────┬────┘
                         │
              ┌──────────┴──────────┐
              │                     │
         Has Session?          No Session
              │                     │
              ▼                     ▼
        ┌──────────┐         ┌──────────┐
        │   Home   │         │  Login   │
        │  Screen  │         │  Screen  │
        └────┬─────┘         └──────────┘
             │
    ┌────┬───┴───┬────┐
    ▼    ▼       ▼    ▼
 Visits Sales  Stats Profile
    │    │              │
    ▼    ▼              ▼
 Detail Detail      Sign Out
 Screen Screen     → Login
```

---

## 🎨 UI Showcase

### Bottom Navigation
```
┌─────────────────────────────────────┐
│                                     │
│  [ 🗺 Visits ] [ 💰 Sales ]        │
│                  (+)                │
│          [ 📊 Stats ] [ 👤 Profile ]│
│                                     │
└─────────────────────────────────────┘
```

### FAB Action Chooser
Pressing **+** opens a beautifully animated popup:
- 📍 **Record Field Visit** → Slide-up bottom sheet form
- 💵 **Record Sale** → Slide-up bottom sheet form

---

## 🛡️ Security

| Layer | Implementation |
|-------|---------------|
| **Authentication** | Supabase Auth (email/password) |
| **Authorization** | PostgreSQL Row Level Security (RLS) |
| **API Security** | JWT-based anon key with RLS enforcement |
| **Data Isolation** | Users only see their own records |

---

## 🗺️ Roadmap

- [ ] 📸 **Photo Attachments** — Capture visit photos with camera plugin
- [ ] 📍 **GPS Location** — Auto-tag visits with geolocation
- [ ] 🔔 **Push Notifications** — Follow-up reminders via FCM
- [ ] 📱 **Offline Mode** — Queue operations when offline, sync on reconnect
- [ ] 📈 **Advanced Charts** — fl_chart integration for richer analytics
- [ ] 🔐 **Google OAuth** — Social sign-in alongside email/password
- [ ] 🌍 **Multi-language** — Somali & English localization

---

## 👥 Team

| Role | Responsibility |
|------|---------------|
| **Admin** | Full access — manages all visits, sales, users |
| **Manager** | Field operations — records visits and sales |

---

## 📄 License

This project is **proprietary and confidential**. Unauthorized copying, distribution, or modification is strictly prohibited.

---

<p align="center">
  <strong>Built with 💜 using Flutter & Supabase</strong>
  <br/>
  <em>MarketPro — Powering Field Sales, One Visit at a Time</em>
</p>
