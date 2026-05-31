# 🍬 Sweet Shop — Flutter App

A complete sweet shop mobile app for **owners** to manage products & orders,
and **customers** to browse, add to cart, and pay — built with Flutter + Supabase + Razorpay.

---

## 📱 What's Inside

| Feature | Owner | Customer |
|---|---|---|
| Login / Register | ✅ | ✅ |
| Dashboard with stats | ✅ | — |
| Add / Edit / Delete products | ✅ | — |
| Toggle product availability | ✅ | — |
| Upload product photos | ✅ | — |
| View & manage all orders | ✅ | — |
| Update order status | ✅ | — |
| Browse products by category | — | ✅ |
| Search products | — | ✅ |
| Add to cart / update qty | — | ✅ |
| Place orders with Razorpay | — | ✅ |
| UPI / Cards / NetBanking / Wallets | — | ✅ |
| View order history | — | ✅ |
| Edit profile & address | — | ✅ |

---

## 🛠️ What You Need to Install

### 1. Flutter SDK
- Download from https://docs.flutter.dev/get-started/install
- Choose your OS (Windows / macOS / Linux)
- Add Flutter to your PATH
- Run `flutter doctor` to check everything is OK

### 2. Android Studio (for Android)
- Download from https://developer.android.com/studio
- Install the Flutter & Dart plugins inside Android Studio

### 3. Xcode (for iOS — Mac only)
- Download from the Mac App Store
- Run `xcode-select --install`

### 4. VS Code (recommended editor)
- Download from https://code.visualstudio.com
- Install the **Flutter** extension

---

## 🔥 Supabase Setup (Free)

1. Go to https://supabase.com → Sign up → New Project
2. Name it `sweetshop`, choose a strong DB password, pick region **South Asia (Mumbai)**
3. Wait for project to be ready (~1 min)
4. Go to **SQL Editor** → **New Query**
5. Paste the entire contents of `supabase_setup.sql` and click **Run**
6. Go to **Storage** → **New Bucket** → name it `product-images` → tick **Public** → Create
7. Go to **Project Settings** → **API** → copy:
   - `Project URL` → paste in `lib/config/supabase_config.dart` as `supabaseUrl`
   - `anon public` key → paste as `supabaseAnonKey`

---

## 💳 Razorpay Setup (Free to start)

1. Go to https://dashboard.razorpay.com → Sign up
2. Complete basic KYC (PAN card)
3. Go to **Settings** → **API Keys** → **Generate Test Key**
4. Copy the **Key ID** (starts with `rzp_test_`)
5. Paste it in `lib/config/supabase_config.dart` as `razorpayKeyId`
6. When ready to go live, generate a **Live Key** (`rzp_live_`) and replace

---

## 🚀 Running the App

```bash
# 1. Open terminal in the sweetshop folder
cd sweetshop

# 2. Get all dependencies
flutter pub get

# 3. Connect your Android phone via USB (enable Developer Mode + USB Debugging)
#    OR start an Android emulator in Android Studio

# 4. Run the app
flutter run

# To build a release APK
flutter build apk --release
# APK will be at: build/app/outputs/flutter-apk/app-release.apk
```

---

## 👑 Creating the Owner Account

1. Register normally in the app with your email
2. Go to Supabase → **Table Editor** → `users` table
3. Find your row and change `role` from `customer` to `owner`
4. **Or** run this SQL:
   ```sql
   update public.users set role = 'owner' where email = 'your@email.com';
   ```
5. Log out and log back in — you'll see the Owner dashboard

---

## 📂 Project Structure

```
lib/
├── main.dart                    # App entry point
├── config/
│   ├── app_theme.dart           # Colors, fonts, button styles
│   └── supabase_config.dart     # ⚠️ Put your keys here
├── models/
│   └── app_models.dart          # User, Product, Order, CartItem
├── providers/
│   ├── auth_provider.dart       # Login, register, logout
│   ├── product_provider.dart    # CRUD products + image upload
│   ├── cart_provider.dart       # Cart state management
│   └── order_provider.dart      # Place & fetch orders
├── screens/
│   ├── auth/
│   │   ├── splash_screen.dart
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── customer/
│   │   ├── customer_home.dart       # Bottom nav shell
│   │   ├── shop_screen.dart         # Product grid + search
│   │   ├── product_detail_screen.dart
│   │   ├── cart_screen.dart
│   │   ├── checkout_screen.dart     # Razorpay payment
│   │   ├── orders_screen.dart
│   │   └── profile_screen.dart
│   └── owner/
│       ├── owner_home.dart          # Bottom nav shell
│       ├── owner_dashboard_screen.dart
│       ├── manage_products_screen.dart
│       ├── add_edit_product_screen.dart
│       ├── owner_orders_screen.dart
│       └── owner_profile_screen.dart
└── firebase_options.dart        # (not used — Supabase replaces Firebase)
```

---

## 📦 Packages Used

| Package | Purpose |
|---|---|
| `supabase_flutter` | Database, Auth, Storage |
| `provider` | State management |
| `razorpay_flutter` | Payments (UPI, Cards, etc.) |
| `image_picker` | Pick photos from gallery/camera |
| `cached_network_image` | Load & cache product images |
| `shimmer` | Loading skeleton animations |
| `badges` | Cart count badge on tab bar |
| `fluttertoast` | Toast messages |
| `intl` | Date/number formatting |
| `uuid` | Generate unique order IDs |
| `shared_preferences` | Local storage |

---

## 💰 Cost Summary

| Service | Free Tier | Paid |
|---|---|---|
| Supabase | 500MB DB, 1GB storage, 50k users | $25/mo |
| Razorpay | Free to start | 2% per transaction |
| Flutter | Always free | — |
| Google Play Store | $25 one-time | — |
| Apple App Store | $99/year | — |

---

## ❓ Common Issues

**`flutter pub get` fails** → Make sure Flutter is installed and in PATH  
**Supabase connection error** → Double-check URL and anon key in `supabase_config.dart`  
**Razorpay not opening** → Make sure `rzp_test_` key is correct; test mode works without KYC  
**Images not loading** → Make sure `product-images` bucket is set to **Public** in Supabase Storage  
**Can't see owner dashboard** → Update your `role` to `owner` in Supabase users table  
