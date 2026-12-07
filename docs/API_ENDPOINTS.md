# Hopkid Delivery Partner API Contract

Base URL configured via `--dart-define=API_BASE_URL=...` (Dio Bearer token injected via `FlutterSecureStorage`).

| Module | Method & Path | Purpose |
| :--- | :--- | :--- |
| Auth | `POST /partner/auth/send-otp` | Send 4-digit OTP to mobile number |
| Auth | `POST /partner/auth/verify-otp` | Verify OTP and issue JWT `accessToken` |
| Profile | `GET /partner/profile` | Fetch delivery partner profile & verification |
| Profile | `PATCH /partner/profile` | Update personal & vehicle details |
| Availability | `PATCH /partner/availability` | Toggle Online/Offline status |
| Dashboard | `GET /partner/dashboard` | Fetch today's overview & incoming order |
| Orders | `GET /partner/orders?status=` | List new, active, delivered, rejected orders |
| Orders | `POST /partner/orders/:id/accept` | Accept incoming order (idempotent) |
| Orders | `POST /partner/orders/:id/reject` | Reject incoming order |
| Orders | `POST /partner/orders/:id/pickup` | Confirm hub pickup (`outForDelivery`) |
| Delivery | `POST /partner/orders/:id/verify-otp` | Validate customer delivery OTP |
| Delivery | `POST /partner/orders/:id/complete` | Multipart proof photos + OTP completion |
| Earnings | `GET /partner/earnings?range=` | Total, month, week, today, salary & payouts |
| Documents | `GET /partner/documents`, `POST /partner/documents/:id` | Upload & track verification status |
| Bank | `GET /partner/bank`, `PUT /partner/bank` | Manage payout bank details |
| Attendance | `GET /partner/attendance`, `POST /partner/attendance/check-in`, `check-out` | Shift check-in/out & history |
| Notifications | `GET /partner/notifications` | Order, earnings & status alerts |
