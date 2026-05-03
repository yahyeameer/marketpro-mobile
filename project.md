Build a Flutter 3 mobile app for Field Marketers and Sales Agents.
Backend: Supabase (same project as web dashboard).

AUTH:
- Email/password login using supabase_flutter package
- Same credentials work on web and mobile
- On login, fetch user role from users table
- If role is "field_marketer" → show Visit screens
- If role is "sales_agent" → show Sales screens

DATABASE (same Supabase project):
Tables already exist:
- users, field_visits, sales, leads (see schema above)

SCREENS:

Shared:
- SplashScreen → check session → route to login or home
- LoginScreen → email + password, Supabase signIn
- HomeScreen → role-based bottom nav

Field Marketer flow:
- VisitsListScreen → list own visits, sorted by date
- NewVisitScreen → form: company, contact, phone, email, 
  visit_date (date picker), status (dropdown), notes
  → INSERT into field_visits with user_id
- VisitDetailScreen → view + edit own visit
- MyStatsScreen → count of visits, leads, converted

Sales Agent flow:
- SalesListScreen → list own sales, sorted by date
- NewSaleScreen → form: customer name, service (dropdown), 
  price (number input), sale_date (date picker)
  → INSERT into sales with user_id
- SaleDetailScreen → view own sale
- MyStatsScreen → count of sales, total revenue generated

REALTIME:
- Supabase Realtime stream on own rows
- List screens refresh automatically on new inserts

UI:
- Material 3 design, clean and minimal
- Bottom navigation bar (2–3 tabs per role)
- Form validation before submit
- Loading indicators on all async actions
- Error snackbars on failure

SUPABASE CONFIG (lib/config.dart):
const supabaseUrl = 'https://xxxx.supabase.co';
const supabaseAnonKey = 'your-anon-key';

RLS NOTE:
- Users can only read/write their own rows (user_id = auth.uid())
- Admin/Manager bypass handled on web side