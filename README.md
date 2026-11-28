# MediStore - Flutter prototype (general medicine store)

A prototype Android app that shows the full purchase flow:

1. **Browse** - search, category chips, product list
2. **Product details** - price, MRP, discount, Rx badge, add to cart
3. **Cart** - change quantity, bill details, free-delivery hint
4. **Prescription step** - appears only when the cart has an Rx medicine (upload is simulated)
5. **Checkout (3 steps)** - delivery address -> payment method -> review and place order
6. **Order confirmation** - order ID, summary
7. **My orders** - order list and a tracking timeline (with a demo button to move the status forward)

All data is sample data kept in memory. There is no server, no real payment and no real prescription upload.

## How to run it

1. Install Flutter: https://docs.flutter.dev/get-started/install and run `flutter doctor`.
2. Create a fresh project:
   ```
   flutter create medistore --platforms android
   cd medistore
   ```
3. Copy the `lib` folder and the `test` folder from this zip into the new project and **replace** the existing ones.
   No extra packages are needed, so do not change `pubspec.yaml`.
4. Connect a phone (USB debugging on) or start an Android emulator, then:
   ```
   flutter run
   ```
5. To build an installable APK:
   ```
   flutter build apk --release
   ```
   The file is created at `build/app/outputs/flutter-apk/app-release.apk`. Copy it to a phone and install it.

## Folder guide

| File | What it does |
|---|---|
| `lib/main.dart` | App start, theme |
| `lib/models.dart` | Product, CartItem, Order classes |
| `lib/data.dart` | Sample medicines and categories (edit this to add your own) |
| `lib/app_state.dart` | Cart, orders, prices, delivery fee logic |
| `lib/widgets.dart` | Shared pieces: product card, quantity buttons, bill summary |
| `lib/screens/` | One file per screen |

Business rules you can change quickly in `app_state.dart`: free delivery above Rs 499, Rs 40 delivery charge, maximum 10 per item.

## To make it a real app (next steps)

- Real product list and stock from a backend (Firebase, Supabase or your own API)
- User login with phone OTP
- Real prescription upload with the `image_picker` package and a pharmacist approval screen
- Real payments (for example Razorpay) and order status updates from the server
- Saved addresses, reorder, push notifications
- Rules for selling medicines online differ by country. In India you need a valid pharmacy licence and pharmacist verification for prescription medicines, so check the local rules before going live.
