# StitchUp Architecture Flow Diagrams

## 1. App Initialization Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                           main.dart                              │
│                                                                  │
│  1. WidgetsFlutterBinding.ensureInitialized()                   │
│  2. await Supabase.initialize(url, anonKey)                     │
│  3. runApp(ProviderScope(child: StitchUpApp()))                 │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                      StitchUpApp Widget                          │
│                   (ConsumerWidget)                              │
│                                                                  │
│  • Watch authStateProvider (StreamProvider<User?>)              │
│  • Watch settingsProvider (FutureProvider<AppSettings?>)        │
│  • Configure Theme (Light/Dark, Primary Color)                  │
│  • Decide Initial Route                                         │
└────────────────────────┬────────────────────────────────────────┘
                         │
           ┌─────────────┴─────────────┐
           │                           │
           ▼                           ▼
    ┌──────────────┐          ┌──────────────┐
    │ LoginScreen  │          │ HomeScreen   │
    │              │          │              │
    │ authState    │          │ authState    │
    │ == null      │          │ != null      │
    └──────────────┘          └──────────────┘
           │                           │
           │                           ▼
           │                  ┌──────────────────┐
           │                  │ Bottom Nav Tabs  │
           │                  │                  │
           │                  │ • Dashboard      │
           │                  │ • Customers      │
           │                  │ • Orders         │
           │                  │ • Settings       │
           │                  └──────────────────┘
           │
           ▼
    ┌──────────────────────────────────┐
    │ Sign In / Sign Up                │
    │                                  │
    │ 1. User enters credentials       │
    │ 2. Call SupabaseService.signIn() │
    │ 3. Supabase validates user       │
    │ 4. authStateProvider updates     │
    │ 5. Navigate to HomeScreen        │
    └──────────────────────────────────┘
```

## 2. Clean Architecture Layers

```
┌───────────────────────────────────────────────────────────────────┐
│                         UI LAYER (Presentation)                    │
│                                                                    │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐            │
│  │   Screens    │  │   Widgets    │  │   Dialogs    │            │
│  │              │  │              │  │              │            │
│  │ • Login      │  │ • FormBuilder│  │ • Confirm    │            │
│  │ • Dashboard  │  │ • StatCard   │  │ • Error      │            │
│  │ • Customers  │  │ • ListTile   │  │ • Loading    │            │
│  └──────────────┘  └──────────────┘  └──────────────┘            │
│                                                                    │
└─────────────────────────────┬──────────────────────────────────────┘
                              │ ref.watch(), ref.read()
                              ▼
┌───────────────────────────────────────────────────────────────────┐
│                   STATE MANAGEMENT (Riverpod)                      │
│                                                                    │
│  ┌────────────────┐  ┌──────────────────┐  ┌──────────────────┐  │
│  │   Providers    │  │  StateNotifiers  │  │  StreamProvider  │  │
│  │                │  │                  │  │                  │  │
│  │ • customers    │  │ • CustomerList   │  │ • authState      │  │
│  │ • orders       │  │ • OrderList      │  │                  │  │
│  │ • payments     │  │ • PaymentList    │  │                  │  │
│  └────────────────┘  └──────────────────┘  └──────────────────┘  │
│                                                                    │
└─────────────────────────────┬──────────────────────────────────────┘
                              │ service methods
                              ▼
┌───────────────────────────────────────────────────────────────────┐
│                      DATA LAYER (Services)                         │
│                                                                    │
│  ┌───────────────────────────────────────────────────────────┐    │
│  │              SupabaseService                               │    │
│  │                                                            │    │
│  │  • Auth Methods      (signIn, signUp, signOut)            │    │
│  │  • Customer Methods  (get, create, update, delete)        │    │
│  │  • Measurement Methods (get, create, update)              │    │
│  │  • Order Methods     (get, create, update, delete)        │    │
│  │  • Payment Methods   (get, create, update, delete)        │    │
│  │  • Settings Methods  (get, upsert)                        │    │
│  │  • Report Methods    (SQL views)                          │    │
│  └───────────────────────────────────────────────────────────┘    │
│                                                                    │
└─────────────────────────────┬──────────────────────────────────────┘
                              │ HTTP/WebSocket
                              ▼
┌───────────────────────────────────────────────────────────────────┐
│                    SUPABASE BACKEND                                │
│                                                                    │
│  ┌────────────────┐  ┌──────────────────┐  ┌──────────────────┐  │
│  │  Supabase Auth │  │  Supabase DB     │  │  Supabase Storage│  │
│  │                │  │                  │  │  (Future)        │  │
│  │ • JWT Tokens   │  │ • PostgreSQL     │  │                  │  │
│  │ • Session Mgmt │  │ • RLS Policies   │  │ • Images         │  │
│  │ • User Store   │  │ • Indexes        │  │ • Files          │  │
│  └────────────────┘  └──────────────────┘  └──────────────────┘  │
│                                                                    │
└─────────────────────────────┬──────────────────────────────────────┘
                              │ SQL Queries
                              ▼
┌───────────────────────────────────────────────────────────────────┐
│                       DOMAIN LAYER (Business Logic)                │
│                                                                    │
│  ┌────────────────┐  ┌──────────────────┐  ┌──────────────────┐  │
│  │     Models     │  │      Enums       │  │      Config      │  │
│  │  (Freezed)     │  │                  │  │                  │  │
│  │                │  │ • OrderStatus    │  │ • Measurement    │  │
│  │ • Customer     │  │ • PaymentMode    │  │   Field Defs     │  │
│  │ • Measurement  │  │ • MeasurementType│  │                  │  │
│  │ • Order        │  │                  │  │                  │  │
│  │ • Payment      │  │                  │  │                  │  │
│  └────────────────┘  └──────────────────┘  └──────────────────┘  │
│                                                                    │
└───────────────────────────────────────────────────────────────────┘
```

## 3. Data Flow: Create Customer Example

```
┌─────────────────────────────────────────────────────────────────┐
│ 1. USER ACTION                                                   │
│    CustomerFormSheet: User fills form and taps "Save"          │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 2. STATE MANAGEMENT                                              │
│    ref.read(customerListNotifierProvider.notifier)              │
│       .createCustomer(customer)                                 │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 3. BUSINESS LOGIC                                                │
│    CustomerListNotifier.createCustomer(customer)                │
│    • Set state to loading                                       │
│    • Call service layer                                         │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 4. SERVICE LAYER                                                 │
│    SupabaseService.createCustomer(customer)                     │
│    • Prepare JSON data                                          │
│    • Add user_id from auth.uid()                                │
│    • Format dates                                               │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 5. SUPABASE CLIENT                                               │
│    _client.from('customers').insert(data).select().single()     │
│    • Send HTTP POST request                                     │
│    • Include auth JWT in headers                                │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 6. ROW LEVEL SECURITY                                            │
│    POLICY: "User customers only"                                │
│    USING (user_id = auth.uid())                                 │
│    • Validate JWT token                                         │
│    • Extract user_id from token                                 │
│    • Verify user_id matches auth.uid()                          │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 7. POSTGRESQL                                                    │
│    INSERT INTO customers (id, user_id, name, phone, ...)        │
│    RETURNING *                                                  │
│    • Validate constraints                                       │
│    • Execute insert                                             │
│    • Return created row                                         │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼ (Response flows back up)
┌─────────────────────────────────────────────────────────────────┐
│ 8. DESERIALIZATION                                               │
│    Customer.fromJson(response)                                  │
│    • Parse JSON to Dart object                                  │
│    • Type-safe model (Freezed)                                  │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 9. STATE UPDATE                                                  │
│    • customerListNotifierProvider.loadCustomers()               │
│    • ref.invalidate(customersProvider)                          │
│    • state = AsyncValue.data(updatedCustomers)                  │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 10. UI REBUILD                                                   │
│     • Riverpod notifies all watchers                            │
│     • CustomerListScreen rebuilds                               │
│     • New customer appears in list                              │
│     • Loading indicator disappears                              │
│     • Success message shown                                     │
└─────────────────────────────────────────────────────────────────┘
```

## 4. Database Schema Relationships

```
┌──────────────────┐
│   auth.users     │
│  (Supabase Auth) │
│                  │
│ • id (UUID) PK   │
│ • email          │
│ • created_at     │
└────────┬─────────┘
         │
         │ 1:1
         ├─────────────────────────────────────────┐
         │                                         │
         ▼                                         ▼
┌──────────────────┐                      ┌──────────────────┐
│    profiles      │                      │    settings      │
│                  │                      │                  │
│ • id (FK) PK     │                      │ • user_id (FK) PK│
│ • name           │                      │ • dark_mode      │
│ • phone          │                      │ • primary_color  │
└──────────────────┘                      └──────────────────┘

         │ 1:N
         ▼
┌──────────────────┐
│    customers     │
│                  │
│ • id (UUID) PK   │
│ • user_id (FK)   │───────┐
│ • name           │       │ 1:N
│ • phone          │       │
│ • joined_date    │       │
│ • remarks        │       │
└──────────────────┘       │
         │                 │
         │ 1:N             │
         ├─────────────────┼─────────────────┐
         │                 │                 │
         ▼                 ▼                 ▼
┌──────────────────┐  ┌──────────────┐  ┌──────────────┐
│  measurements    │  │    orders    │  │   payments   │
│                  │  │              │  │              │
│ • id (UUID) PK   │  │ • id (PK)    │  │ • id (PK)    │
│ • user_id (FK)   │  │ • user_id(FK)│  │ • user_id(FK)│
│ • customer_id(FK)│  │ • customer(FK│  │ • customer(FK│
│ • type (enum)    │  │ • order_date │  │ • order_id(FK│
└────────┬─────────┘  │ • delivery   │  │ • amount     │
         │            │ • status     │  │ • mode (enum)│
         │ 1:1        │ • remarks    │  │ • is_received│
         ├────────────┴──────────────┘  └──────────────┘
         │
         │ Type-specific (1:1 with measurement)
         ├─────────────────┬─────────────────┐
         ▼                 ▼                 ▼
┌──────────────────┐  ┌──────────────┐  ┌──────────────┐
│chudi_measurements│  │blouse_measure│  │maxi_measure  │
│                  │  │              │  │              │
│ • id (PK)        │  │ • id (PK)    │  │ • id (PK)    │
│ • measurement(FK)│  │ • measure(FK)│  │ • measure(FK)│
│ • top_length     │  │ • height     │  │ • full_height│
│ • chest          │  │ • chest      │  │ • top_length │
│ • hip            │  │ • hip        │  │ • chest      │
│ • waist          │  │ • sleeve_len │  │ • hip        │
│ • sleeve_length  │  │ • arm_hole   │  │ • waist      │
│ • arm_hole       │  │ • neck_front │  │ • sleeve_len │
│ • cap_height     │  │ • neck_back  │  │ • arm_hole   │
│ • front_neck     │  │ • shoulder   │  │ • cap_height │
│ • back_neck      │  │ • front_len  │  │ • front_neck │
│ • shoulder       │  └──────────────┘  │ • back_neck  │
│ • pant_length    │                    │ • shoulder   │
│ • pant_waist     │                    └──────────────┘
│ • pant_bottom    │
└──────────────────┘

SQL Views (Aggregated Data)
─────────────────────────────
┌─────────────────────────────┐
│    v_order_summary          │
│                             │
│ • user_id                   │
│ • total_orders              │
│ • delivered_orders          │
│ • in_progress_orders        │
└─────────────────────────────┘

┌─────────────────────────────┐
│    v_payment_summary        │
│                             │
│ • user_id                   │
│ • total_received            │
│ • total_pending             │
└─────────────────────────────┘

┌─────────────────────────────┐
│    v_customer_report        │
│                             │
│ • customer_id, user_id      │
│ • name, phone               │
│ • total_orders              │
│ • completed_orders          │
│ • in_progress_orders        │
│ • received_amount           │
│ • pending_amount            │
└─────────────────────────────┘

┌─────────────────────────────┐
│    v_date_payment_report    │
│                             │
│ • user_id, payment_date     │
│ • payment_mode              │
│ • payment_count             │
│ • received_amount           │
│ • pending_amount            │
│ • total_amount              │
└─────────────────────────────┘

┌─────────────────────────────┐
│  v_customer_delivery_summary│
│                             │
│ • customer_id, user_id      │
│ • name, delivery_date       │
│ • orders_count              │
│ • delivered_count           │
└─────────────────────────────┘
```

## 5. Riverpod Provider Dependencies

```
                    ┌───────────────────────┐
                    │ supabaseClientProvider│
                    │   (Provider)          │
                    │                       │
                    │ Returns:              │
                    │ SupabaseClient        │
                    └───────────┬───────────┘
                                │
                                ▼
                    ┌───────────────────────┐
                    │supabaseServiceProvider│
                    │   (Provider)          │
                    │                       │
                    │ Returns:              │
                    │ SupabaseService       │
                    └───────────┬───────────┘
                                │
                ┌───────────────┼───────────────┐
                │               │               │
                ▼               ▼               ▼
     ┌──────────────┐  ┌──────────────┐  ┌──────────────┐
     │authStateProvider customerProvider orderProvider  │
     │(StreamProvider)│(FutureProvider) │(FutureProvider)│
     │                │.family          │               │
     │ Returns:       │                 │ Returns:      │
     │ User?          │ Returns:        │ Order?        │
     │                │ Customer?       │               │
     └────────────────┘ └──────────────┘  └──────────────┘
                │
                ▼
     ┌──────────────────┐
     │currentUserProvider│
     │   (Provider)      │
     │                   │
     │ Returns:          │
     │ User?             │
     └───────────────────┘

                ┌────────────────────────────┐
                │ supabaseServiceProvider    │
                └────────────┬───────────────┘
                             │
       ┌─────────────────────┼─────────────────────┐
       │                     │                     │
       ▼                     ▼                     ▼
┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
│customersProvider │  │ ordersProvider   │  │ paymentsProvider │
│(FutureProvider)  │  │(FutureProvider)  │  │(FutureProvider)  │
│                  │  │                  │  │                  │
│ Returns:         │  │ Returns:         │  │ Returns:         │
│ List<Customer>   │  │ List<Order>      │  │ List<Payment>    │
└──────────────────┘  └──────────────────┘  └──────────────────┘
       │                     │                     │
       ▼                     ▼                     ▼
┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
│customerList      │  │ orderList        │  │ paymentList      │
│NotifierProvider  │  │ NotifierProvider │  │ NotifierProvider │
│                  │  │                  │  │                  │
│ StateNotifier:   │  │ StateNotifier:   │  │ StateNotifier:   │
│ • load()         │  │ • load()         │  │ • load()         │
│ • create()       │  │ • create()       │  │ • create()       │
│ • update()       │  │ • update()       │  │ • update()       │
│ • delete()       │  │ • delete()       │  │ • delete()       │
└──────────────────┘  └──────────────────┘  └──────────────────┘

                ┌────────────────────────────┐
                │ supabaseServiceProvider    │
                └────────────┬───────────────┘
                             │
       ┌─────────────────────┼─────────────────────┐
       │                     │                     │
       ▼                     ▼                     ▼
┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
│orderSummary      │  │ paymentSummary   │  │ customerReport   │
│Provider          │  │ Provider         │  │ Provider         │
│(FutureProvider)  │  │(FutureProvider)  │  │(FutureProvider)  │
│                  │  │                  │  │                  │
│ Returns:         │  │ Returns:         │  │ Returns:         │
│ Map<String, dyn> │  │ Map<String, dyn> │  │ List<Map<>>      │
│                  │  │                  │  │                  │
│ Source:          │  │ Source:          │  │ Source:          │
│ v_order_summary  │  │v_payment_summary │  │v_customer_report │
└──────────────────┘  └──────────────────┘  └──────────────────┘

┌────────────────────────────┐
│ supabaseServiceProvider    │
└────────────┬───────────────┘
             │
             ▼
┌────────────────────────────┐
│    settingsProvider        │
│   (FutureProvider)         │
│                            │
│ Returns:                   │
│ AppSettings?               │
│                            │
│ Used by:                   │
│ • Theme configuration      │
│ • Dark mode toggle         │
│ • Primary color selection  │
└────────────────────────────┘
```

## 6. MCP Tools Integration

```
┌───────────────────────────────────────────────────────────────────┐
│                    DART MCP TOOLS                                  │
│                                                                    │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐│
│  │  analyze_files   │  │  hot_reload      │  │  run_tests       ││
│  │                  │  │                  │  │                  ││
│  │ • Syntax errors  │  │ • Instant update │  │ • Unit tests     ││
│  │ • Deprecations   │  │ • State preserve │  │ • Widget tests   ││
│  │ • Type issues    │  │ • Fast iteration │  │ • Integration    ││
│  └──────────────────┘  └──────────────────┘  └──────────────────┘│
│                                                                    │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐│
│  │ get_widget_tree  │  │ hover            │  │ resolve_symbol   ││
│  │                  │  │                  │  │                  ││
│  │ • Widget inspect │  │ • Type info      │  │ • Find all refs  ││
│  │ • Hierarchy view │  │ • Doc strings    │  │ • Navigate code  ││
│  │ • Debug layout   │  │ • Signatures     │  │ • Refactor safe  ││
│  └──────────────────┘  └──────────────────┘  └──────────────────┘│
└───────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌───────────────────────────────────────────────────────────────────┐
│                  FLUTTER APP (StitchUp)                            │
│                                                                    │
│  • Real-time code analysis                                        │
│  • Hot reload on save                                             │
│  • Widget tree inspection                                         │
│  • Symbol navigation                                              │
│  • Automated testing                                              │
└─────────────────────────────┬─────────────────────────────────────┘
                              │
                              ▼
┌───────────────────────────────────────────────────────────────────┐
│                   SUPABASE MCP TOOLS                               │
│                                                                    │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐│
│  │  list_tables     │  │  execute_sql     │  │  apply_migration ││
│  │                  │  │                  │  │                  ││
│  │ • Schema inspect │  │ • Query data     │  │ • Deploy schema  ││
│  │ • Column info    │  │ • Test queries   │  │ • Version track  ││
│  │ • RLS status     │  │ • Debug issues   │  │ • Rollback safe  ││
│  └──────────────────┘  └──────────────────┘  └──────────────────┘│
│                                                                    │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐│
│  │  get_advisors    │  │  get_logs        │  │  list_migrations ││
│  │                  │  │                  │  │                  ││
│  │ • Performance    │  │ • Error tracking │  │ • Migration hist ││
│  │ • Index hints    │  │ • Debug info     │  │ • Version check  ││
│  │ • Query optimize │  │ • Audit trail    │  │ • Schema sync    ││
│  └──────────────────┘  └──────────────────┘  └──────────────────┘│
└───────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌───────────────────────────────────────────────────────────────────┐
│                   SUPABASE BACKEND                                 │
│                                                                    │
│  • Schema management via MCP                                      │
│  • Query testing and optimization                                 │
│  • Performance monitoring                                         │
│  • Error tracking and debugging                                   │
│  • Migration deployment                                           │
└───────────────────────────────────────────────────────────────────┘
```

## 7. Feature Flow: Dashboard

```
┌─────────────────────────────────────────────────────────────────┐
│                     DashboardScreen                              │
│                                                                  │
│  Watches 5 Report Providers:                                    │
│  1. orderSummaryProvider                                        │
│  2. paymentSummaryProvider                                      │
│  3. customerReportProvider                                      │
│  4. datePaymentReportProvider                                   │
│  5. customerDeliverySummaryProvider                             │
└────────────────────────┬────────────────────────────────────────┘
                         │
          ┌──────────────┴──────────────┐
          │                             │
          ▼                             ▼
┌─────────────────────┐       ┌─────────────────────┐
│ SupabaseService     │       │ SupabaseService     │
│ .getOrderSummary()  │       │ .getPaymentSummary()│
│                     │       │                     │
│ Query:              │       │ Query:              │
│ v_order_summary     │       │ v_payment_summary   │
│ WHERE user_id = xxx │       │ WHERE user_id = xxx │
└─────────┬───────────┘       └─────────┬───────────┘
          │                             │
          ▼                             ▼
┌─────────────────────────────────────────────────────┐
│              SQL VIEWS                               │
│                                                      │
│ v_order_summary:                                    │
│   SELECT user_id,                                   │
│          COUNT(*) AS total_orders,                  │
│          COUNT(*) FILTER (WHERE status='COMPLETED') │
│            AS delivered_orders,                     │
│          COUNT(*) FILTER (WHERE status='IN_PROGRESS')
│            AS in_progress_orders                    │
│   FROM orders                                       │
│   GROUP BY user_id                                  │
│                                                      │
│ v_payment_summary:                                  │
│   SELECT user_id,                                   │
│          SUM(amount) FILTER (WHERE is_received=true)│
│            AS total_received,                       │
│          SUM(amount) FILTER (WHERE is_received=false)
│            AS total_pending                         │
│   FROM payments                                     │
│   GROUP BY user_id                                  │
└─────────────────────────────────────────────────────┘
          │
          ▼
┌─────────────────────────────────────────────────────┐
│           DASHBOARD UI                               │
│                                                      │
│  ┌──────────────────────────────────────────────┐   │
│  │  Summary Cards                               │   │
│  │  • Total Orders: 45                          │   │
│  │  • Delivered: 30                             │   │
│  │  • In Progress: 15                           │   │
│  │  • Total Received: ₹50,000                   │   │
│  │  • Pending: ₹15,000                          │   │
│  └──────────────────────────────────────────────┘   │
│                                                      │
│  ┌──────────────────────────────────────────────┐   │
│  │  Customer Report (List)                      │   │
│  │  • John Doe - 5 orders, ₹5,000 received      │   │
│  │  • Jane Smith - 3 orders, ₹3,000 received    │   │
│  │  • ...                                       │   │
│  └──────────────────────────────────────────────┘   │
│                                                      │
│  ┌──────────────────────────────────────────────┐   │
│  │  Payment Chart (Bar/Line)                    │   │
│  │  [Chart visualization]                       │   │
│  └──────────────────────────────────────────────┘   │
│                                                      │
│  ┌──────────────────────────────────────────────┐   │
│  │  Upcoming Deliveries (Calendar)              │   │
│  │  • 2026-01-20: 3 orders                      │   │
│  │  • 2026-01-22: 5 orders                      │   │
│  │  • ...                                       │   │
│  └──────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────┘
```

---

## 8. Advanced Reports & Analytics Architecture

### 8.1 Reports Module Overview

```
┌───────────────────────────────────────────────────────────────────┐
│              ADVANCED REPORTS & ANALYTICS MODULE                   │
│                    (Enterprise-Grade UI)                           │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │  Sticky Filter Section (Always Visible)                      │ │
│  │                                                               │ │
│  │  Quick Filters:                                              │ │
│  │  [Today] [Yesterday] [Last 7 Days] [Current Month]          │ │
│  │  [Previous Month] [Current Year] [Previous Year] [Custom]   │ │
│  │                                                               │ │
│  │  Date Range:  [Start Date ▼]  →  [End Date ▼]              │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │  TabBar (4 Tabs)                                             │ │
│  │  ┌─────────┬──────────────┬──────────┬─────────┐            │ │
│  │  │Overview │Customer-wise │ Payments │ Trends  │            │ │
│  │  └─────────┴──────────────┴──────────┴─────────┘            │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
│  Tab Content:                                                      │
│  • Overview: 6 metric cards + 2 charts                            │
│  • Customer-wise: Table + Donut chart per customer               │
│  • Payments: Timeline + Line chart + Pie chart                   │
│  • Trends: Multi-line chart + High/Low indicators                │
│                                                                    │
└───────────────────────────────────────────────────────────────────┘
```

### 8.2 Database Architecture for Reports

```
┌───────────────────────────────────────────────────────────────────┐
│                   OPTIMIZED SQL VIEWS FOR ANALYTICS                │
│                                                                    │
│  Base Tables:                                                      │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐                   │
│  │ orders   │    │ payments │    │ customers│                   │
│  │          │    │          │    │          │                   │
│  │ • id     │◄───┤ • id     │    │ • id     │                   │
│  │ • status │    │ • amount │◄───┤ • name   │                   │
│  │ • dates  │    │ • mode   │    │ • phone  │                   │
│  └──────────┘    │ • is_rcvd│    └──────────┘                   │
│                  └──────────┘                                     │
│                                                                    │
│  Aggregated Views (6 New Views):                                  │
│  ┌──────────────────────────────────────────────────────────────┐│
│  │ v_reports_overview                                            ││
│  │ • Total orders, delivered, in-progress                        ││
│  │ • Total received/pending amounts                              ││
│  │ • Active customer count                                       ││
│  │ • Date range metadata                                         ││
│  └──────────────────────────────────────────────────────────────┘│
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐│
│  │ v_customer_analytics                                          ││
│  │ • Customer-wise order breakdown (delivered/in-progress)       ││
│  │ • Payment status (received/pending per customer)              ││
│  │ • Payment mode distribution (CASH/UPI counts)                 ││
│  │ • Most frequent payment mode (MODE() aggregate)               ││
│  │ • Recent activity dates                                       ││
│  └──────────────────────────────────────────────────────────────┘│
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐│
│  │ v_payment_analytics                                           ││
│  │ • Daily payment aggregations                                  ││
│  │ • Payment mode breakdown per day                              ││
│  │ • Customer info with amounts                                  ││
│  └──────────────────────────────────────────────────────────────┘│
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐│
│  │ v_trends_analytics                                            ││
│  │ • Monthly aggregations (received/pending/total)               ││
│  │ • Time dimensions (year, month, month_label)                  ││
│  │ • Payment mode distribution per month                         ││
│  │ • Order metrics for each month                                ││
│  └──────────────────────────────────────────────────────────────┘│
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐│
│  │ v_payment_mode_distribution                                   ││
│  │ • Payment mode totals with percentages                        ││
│  │ • Optimized for pie/donut charts                             ││
│  └──────────────────────────────────────────────────────────────┘│
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐│
│  │ v_order_status_distribution                                   ││
│  │ • Order status counts with percentages                        ││
│  │ • Optimized for status charts                                 ││
│  └──────────────────────────────────────────────────────────────┘│
│                                                                    │
│  RPC Functions (Dynamic Filtering):                               │
│  ┌──────────────────────────────────────────────────────────────┐│
│  │ fn_get_reports_overview(user_id, start_date, end_date)       ││
│  │ • Accepts date range parameters                               ││
│  │ • Returns filtered aggregated metrics                         ││
│  └──────────────────────────────────────────────────────────────┘│
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐│
│  │ fn_get_monthly_collections(user_id, year)                    ││
│  │ • Returns 12-month data for specified year                    ││
│  │ • Optimized for bar/line charts                               ││
│  └──────────────────────────────────────────────────────────────┘│
│                                                                    │
└───────────────────────────────────────────────────────────────────┘

Performance Optimizations:
┌────────────────────────────────────────┐
│ Composite Indexes:                     │
│ • (user_id, order_date)               │
│ • (user_id, payment_date)             │
│ • (user_id, payment_mode)             │
│ • (user_id, status)                   │
│                                        │
│ Partial Indexes:                       │
│ • WHERE status = 'COMPLETED'          │
│ • WHERE is_received = true            │
│                                        │
│ Covering Indexes:                      │
│ • Include frequently selected columns  │
└────────────────────────────────────────┘
```

### 8.3 State Management Architecture

```
┌───────────────────────────────────────────────────────────────────┐
│            CENTRALIZED FILTER STATE MANAGEMENT                     │
│                                                                    │
│  reportFilterProvider (StateNotifierProvider)                      │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │ ReportFilterNotifier                                          │ │
│  │                                                                │ │
│  │ State: ReportFilter {                                         │ │
│  │   startDate: DateTime?                                        │ │
│  │   endDate: DateTime?                                          │ │
│  │   quickFilter: ReportQuickFilter (enum)                       │ │
│  │   customerId: String?                                         │ │
│  │   paymentMode: String?                                        │ │
│  │   orderStatus: String?                                        │ │
│  │ }                                                              │ │
│  │                                                                │ │
│  │ Methods:                                                       │ │
│  │ • setQuickFilter(filter) → Updates dates automatically       │ │
│  │ • setCustomDateRange(start, end) → Sets custom range         │ │
│  │ • setCustomerId(id) → Filters by customer                    │ │
│  │ • setPaymentMode(mode) → Filters by CASH/UPI                 │ │
│  │ • reset() → Clears all filters                               │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
│  This state is watched by all report providers                     │
│                                                                    │
└────────────────────────┬──────────────────────────────────────────┘
                         │
           ┌─────────────┼─────────────┬─────────────┐
           │             │             │             │
           ▼             ▼             ▼             ▼
┌──────────────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐
│overviewReport    │ │customer  │ │payment   │ │monthly   │
│Provider          │ │Analytics │ │Analytics │ │Trends    │
│                  │ │Provider  │ │Provider  │ │Provider  │
│ Watches:         │ │          │ │          │ │          │
│ • reportFilter   │ │ Watches: │ │ Watches: │ │ Watches: │
│                  │ │ • filter │ │ • filter │ │ • filter │
│ Fetches:         │ │          │ │          │ │          │
│ • Overview data  │ │ Fetches: │ │ Fetches: │ │ Fetches: │
│   with dates     │ │ • Cust.  │ │ • Pymt.  │ │ • Monthly│
│                  │ │   data   │ │   data   │ │   data   │
└──────────────────┘ └──────────┘ └──────────┘ └──────────┘
           │             │             │             │
           └─────────────┴─────────────┴─────────────┘
                         │
                         ▼
              When filter changes:
              • All providers auto-invalidate
              • Re-fetch with new filter
              • UI shows loading → new data
```

### 8.4 Data Flow: Overview Tab

```
┌─────────────────────────────────────────────────────────────────┐
│ 1. USER OPENS OVERVIEW TAB                                      │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 2. WIDGET BUILD                                                  │
│    OverviewTab builds                                           │
│    ref.watch(overviewReportProvider)                            │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 3. PROVIDER READS FILTER                                         │
│    overviewReportProvider reads:                                │
│    final filter = ref.watch(reportFilterProvider)               │
│                                                                  │
│    Gets: {                                                       │
│      startDate: 2026-01-01,                                     │
│      endDate: 2026-01-31,                                       │
│      quickFilter: currentMonth                                  │
│    }                                                             │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 4. SERVICE LAYER CALL                                            │
│    SupabaseService.getOverviewReport(                           │
│      startDate: 2026-01-01,                                     │
│      endDate: 2026-01-31                                        │
│    )                                                             │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 5. SUPABASE RPC CALL                                             │
│    _client.rpc('fn_get_reports_overview', params: {             │
│      p_user_id: 'current-user-uuid',                            │
│      p_start_date: '2026-01-01',                                │
│      p_end_date: '2026-01-31'                                   │
│    })                                                            │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 6. POSTGRESQL FUNCTION EXECUTION                                 │
│                                                                  │
│    SELECT                                                        │
│      COUNT(DISTINCT o.id) AS total_orders,                      │
│      COUNT(*) FILTER (WHERE o.status='COMPLETED') AS delivered, │
│      COUNT(*) FILTER (WHERE o.status='IN_PROGRESS') AS progress,│
│      SUM(p.amount) FILTER (WHERE p.is_received=true) AS rcvd,  │
│      SUM(p.amount) FILTER (WHERE p.is_received=false) AS pend, │
│      COUNT(DISTINCT o.customer_id) AS active_customers          │
│    FROM orders o                                                 │
│    LEFT JOIN payments p ON p.order_id = o.id                   │
│    WHERE o.user_id = 'uuid'                                     │
│      AND o.order_date >= '2026-01-01'                           │
│      AND o.order_date <= '2026-01-31'                           │
│    /* RLS automatically adds: AND o.user_id = auth.uid() */     │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 7. AGGREGATED RESULT                                             │
│    {                                                             │
│      total_orders: 45,                                          │
│      delivered_orders: 30,                                      │
│      in_progress_orders: 15,                                    │
│      total_received: 125000,                                    │
│      total_pending: 25000,                                      │
│      active_customers: 20                                       │
│    }                                                             │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 8. MODEL DESERIALIZATION                                         │
│    OverviewReport.fromJson(response)                            │
│                                                                  │
│    Creates type-safe Dart object:                               │
│    OverviewReport(                                              │
│      totalOrders: 45,                                           │
│      deliveredOrders: 30,                                       │
│      ...                                                         │
│    )                                                             │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 9. PROVIDER CACHES RESULT                                        │
│    Riverpod caches for 5 minutes                                │
│    AsyncValue.data(overviewReport)                              │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ 10. UI RENDERS                                                   │
│     overviewAsync.when(                                         │
│       data: (overview) => Column([                              │
│         // 6 Metric Cards                                       │
│         MetricCard(title: 'Total Orders', value: '45'),         │
│         MetricCard(title: 'Delivered', value: '30'),            │
│         MetricCard(title: 'In Progress', value: '15'),          │
│         MetricCard(title: 'Received', value: '₹1,25,000'),     │
│         MetricCard(title: 'Pending', value: '₹25,000'),        │
│         MetricCard(title: 'Customers', value: '20'),            │
│                                                                  │
│         // Monthly Collections Bar Chart                         │
│         MonthlyCollectionsChart(),                              │
│                                                                  │
│         // Status Distribution Donut Chart                       │
│         StatusDonutChart(),                                     │
│       ])                                                         │
│     )                                                            │
└─────────────────────────────────────────────────────────────────┘

Total Time: ~500-1000ms (optimized with indexes)
```

### 8.5 Filter Change Flow (Real-time Update)

```
┌─────────────────────────────────────────────────────────────────┐
│ USER TAPS "PREVIOUS MONTH" QUICK FILTER                         │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ FilterChip.onSelected() triggered                               │
│ filterNotifier.setQuickFilter(ReportQuickFilter.previousMonth)  │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ ReportFilterNotifier.setQuickFilter()                           │
│                                                                  │
│ 1. Calculate date range:                                        │
│    final lastMonth = DateTime(now.year, now.month - 1)         │
│    final range = DateTimeRange(                                 │
│      start: DateTime(lastMonth.year, lastMonth.month, 1),      │
│      end: DateTime(lastMonth.year, lastMonth.month + 1, 0)     │
│    )                                                             │
│                                                                  │
│ 2. Update state:                                                 │
│    state = state.copyWith(                                      │
│      quickFilter: ReportQuickFilter.previousMonth,              │
│      startDate: range.start,  // 2025-12-01                    │
│      endDate: range.end       // 2025-12-31                    │
│    )                                                             │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ RIVERPOD NOTIFICATION CASCADE                                    │
│                                                                  │
│ reportFilterProvider state changed                              │
│      ↓                                                           │
│ Notifies all watchers:                                          │
│      ↓                                                           │
│ ┌────────────────────────────────────────────┐                  │
│ │ overviewReportProvider        [Invalidated]│                  │
│ │ customerAnalyticsProvider     [Invalidated]│                  │
│ │ paymentAnalyticsProvider      [Invalidated]│                  │
│ │ monthlyTrendsProvider         [Invalidated]│                  │
│ │ paymentModeDistributionProvider [Invalid]  │                  │
│ │ orderStatusDistributionProvider [Invalid]  │                  │
│ └────────────────────────────────────────────┘                  │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ UI LOADING STATES                                                │
│                                                                  │
│ All tab widgets watching providers see:                         │
│ AsyncValue.loading()                                            │
│      ↓                                                           │
│ UI shows:                                                        │
│ • Shimmer skeletons for metric cards                           │
│ • Loading spinner for charts                                    │
│ • "Loading..." text for tables                                 │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼ (simultaneously)
┌─────────────────────────────────────────────────────────────────┐
│ PARALLEL DATA FETCHING                                           │
│                                                                  │
│ All providers re-fetch with new filter:                         │
│                                                                  │
│ ┌──────────────────────────────────────────┐                    │
│ │ Thread 1: getOverviewReport(             │                    │
│ │   '2025-12-01', '2025-12-31')           │                    │
│ └──────────────────────────────────────────┘                    │
│                                                                  │
│ ┌──────────────────────────────────────────┐                    │
│ │ Thread 2: getCustomerAnalytics(          │                    │
│ │   '2025-12-01', '2025-12-31')           │                    │
│ └──────────────────────────────────────────┘                    │
│                                                                  │
│ ┌──────────────────────────────────────────┐                    │
│ │ Thread 3: getPaymentAnalytics(           │                    │
│ │   '2025-12-01', '2025-12-31')           │                    │
│ └──────────────────────────────────────────┘                    │
│                                                                  │
│ ┌──────────────────────────────────────────┐                    │
│ │ Thread 4: getMonthlyTrends(2025)         │                    │
│ └──────────────────────────────────────────┘                    │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼ (~500-1000ms)
┌─────────────────────────────────────────────────────────────────┐
│ DATA ARRIVES & STATE UPDATES                                     │
│                                                                  │
│ Each provider receives data:                                    │
│ AsyncValue.data(newData)                                        │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ UI ANIMATED REBUILD                                              │
│                                                                  │
│ • Metric cards animate to new values                           │
│ • Charts transition smoothly (300ms ease-in-out)               │
│ • Tables fade-in with new data                                 │
│ • Loading indicators disappear                                 │
│                                                                  │
│ User sees:                                                       │
│ ✅ Previous Month: December 2025                                │
│ ✅ Total Orders: 38 (was 45 for current month)                 │
│ ✅ Received: ₹98,000 (was ₹1,25,000)                          │
│ ✅ All charts updated with December data                       │
└─────────────────────────────────────────────────────────────────┘
```

### 8.6 Customer-wise Tab Data Flow

```
┌─────────────────────────────────────────────────────────────────┐
│ USER OPENS CUSTOMER-WISE TAB                                     │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ CustomerWiseTab Widget Build                                    │
│ ref.watch(customerAnalyticsProvider)                            │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ SupabaseService.getCustomerAnalytics(filter)                   │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ SQL VIEW QUERY                                                   │
│                                                                  │
│ SELECT * FROM v_customer_analytics WHERE user_id = 'uuid'      │
│                                                                  │
│ View executes complex aggregation:                              │
│                                                                  │
│ SELECT                                                           │
│   c.id AS customer_id,                                          │
│   c.name AS customer_name,                                      │
│   c.phone,                                                      │
│                                                                  │
│   -- Order status breakdown                                     │
│   COUNT(o.id) AS total_orders,                                  │
│   COUNT(*) FILTER (WHERE o.status='COMPLETED') AS delivered,   │
│   COUNT(*) FILTER (WHERE o.status='IN_PROGRESS') AS progress,  │
│   COUNT(*) FILTER (                                             │
│     WHERE o.id IN (                                             │
│       SELECT order_id FROM payments WHERE is_received=false     │
│     )                                                            │
│   ) AS not_received_count,                                      │
│                                                                  │
│   -- Payment metrics                                            │
│   SUM(p.amount) FILTER (WHERE p.is_received=true) AS rcvd,    │
│   SUM(p.amount) FILTER (WHERE p.is_received=false) AS pend,   │
│   SUM(p.amount) AS total_amount,                               │
│                                                                  │
│   -- Payment mode distribution                                  │
│   COUNT(p.id) FILTER (WHERE p.payment_mode='CASH') AS cash_ct, │
│   COUNT(p.id) FILTER (WHERE p.payment_mode='UPI') AS upi_ct,  │
│                                                                  │
│   -- Most frequent payment mode (PostgreSQL aggregate)          │
│   MODE() WITHIN GROUP (ORDER BY p.payment_mode) AS freq_mode, │
│                                                                  │
│   -- Recent activity                                            │
│   MAX(o.order_date) AS last_order_date,                        │
│   MAX(p.payment_date) AS last_payment_date                     │
│                                                                  │
│ FROM customers c                                                 │
│ LEFT JOIN orders o ON o.customer_id = c.id                     │
│ LEFT JOIN payments p ON p.customer_id = c.id                   │
│ WHERE c.user_id = 'uuid'                                        │
│ GROUP BY c.id, c.name, c.phone                                  │
│ ORDER BY total_amount DESC                                      │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ RESULT SET                                                       │
│                                                                  │
│ [                                                                │
│   {                                                              │
│     customer_id: 'uuid-1',                                      │
│     customer_name: 'Priya Sharma',                              │
│     customer_phone: '9876543210',                               │
│     total_orders: 12,                                           │
│     delivered_count: 10,                                        │
│     in_progress_count: 2,                                       │
│     not_received_count: 1,                                      │
│     received_amount: 25000,                                     │
│     pending_amount: 5000,                                       │
│     total_amount: 30000,                                        │
│     cash_payment_count: 8,                                      │
│     upi_payment_count: 4,                                       │
│     most_frequent_payment_mode: 'CASH',                         │
│     last_order_date: '2026-01-15',                              │
│     last_payment_date: '2026-01-16'                             │
│   },                                                             │
│   { /* More customers... */ }                                   │
│ ]                                                                │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│ UI RENDERS: SORTABLE DATA TABLE                                  │
│                                                                  │
│ ┌──────────────────────────────────────────────────────────────┐│
│ │ Customer Name ▼ │ Orders │ Delivered │ Received │ Pending   ││
│ ├──────────────────────────────────────────────────────────────┤│
│ │ Priya Sharma    │   12   │    10     │ ₹25,000  │ ₹5,000   ││
│ │ [+] Expand      │        │           │          │          ││
│ ├──────────────────────────────────────────────────────────────┤│
│ │ Rajesh Kumar    │    8   │     7     │ ₹18,000  │ ₹2,000   ││
│ │ [+] Expand      │        │           │          │          ││
│ └──────────────────────────────────────────────────────────────┘│
│                                                                  │
│ On Expand:                                                       │
│ ┌──────────────────────────────────────────────────────────────┐│
│ │ Priya Sharma                                 [Collapse ▲]   ││
│ │                                                              ││
│ │ Order Status:                                                ││
│ │ • Delivered: 10   • In Progress: 2   • Not Received: 1     ││
│ │                                                              ││
│ │ Payment Mode Distribution:                                   ││
│ │ [Donut Chart: 67% CASH (8), 33% UPI (4)]                   ││
│ │                                                              ││
│ │ Most Frequent: CASH                                          ││
│ │ Last Order: Jan 15, 2026                                    ││
│ │ Last Payment: Jan 16, 2026                                  ││
│ └──────────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────────┘
```

### 8.7 Chart Component Architecture

```
┌───────────────────────────────────────────────────────────────────┐
│               MODULAR CHART COMPONENTS (fl_chart)                  │
│                                                                    │
│  Base Chart Widget (Abstract)                                      │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │ abstract class BaseChart extends ConsumerWidget              │ │
│  │                                                               │ │
│  │ Features:                                                     │ │
│  │ • Loading state (shimmer skeleton)                           │ │
│  │ • Empty state (custom message)                               │ │
│  │ • Error state (retry button)                                 │ │
│  │ • Theme-aware colors (dark mode support)                     │ │
│  │ • Animated transitions (300ms)                               │ │
│  │ • Touch interactions (tooltips, tap)                         │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
│  Specific Chart Implementations:                                   │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │ MonthlyCollectionsBarChart                                   │ │
│  │ • Extends BaseChart                                          │ │
│  │ • Data: List<MonthlyTrend>                                   │ │
│  │ • Visualization: Vertical bars (received amounts per month)  │ │
│  │ • Features:                                                   │ │
│  │   - Touch tooltip shows month + amount                       │ │
│  │   - Y-axis: ₹ formatted (K for thousands)                   │ │
│  │   - X-axis: 3-letter month abbreviations                    │ │
│  │   - Highlight highest/lowest months                          │ │
│  │   - Smooth animation on data change                          │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │ PaymentModeDonutChart                                        │ │
│  │ • Extends BaseChart                                          │ │
│  │ • Data: List<ChartData> (CASH/UPI percentages)               │ │
│  │ • Visualization: Donut (center space radius: 40)            │ │
│  │ • Features:                                                   │ │
│  │   - Color-coded: Green (CASH), Blue (UPI)                   │ │
│  │   - Percentage labels on sections                            │ │
│  │   - Legend with counts                                       │ │
│  │   - Touch interaction: Enlarge on tap                        │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │ OrderStatusDonutChart                                        │ │
│  │ • Extends BaseChart                                          │ │
│  │ • Data: List<ChartData> (COMPLETED/IN_PROGRESS)              │ │
│  │ • Visualization: Donut with status colors                    │ │
│  │ • Features:                                                   │ │
│  │   - Color-coded: Green (COMPLETED), Orange (IN_PROGRESS)    │ │
│  │   - Percentage labels                                        │ │
│  │   - Legend with order counts                                 │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │ PaymentTrendLineChart                                        │ │
│  │ • Extends BaseChart                                          │ │
│  │ • Data: List<PaymentAnalytics> (daily payments)              │ │
│  │ • Visualization: Multi-line (received, pending, total)       │ │
│  │ • Features:                                                   │ │
│  │   - 3 lines with different colors                            │ │
│  │   - Date range on X-axis                                     │ │
│  │   - Amount on Y-axis (₹ formatted)                          │ │
│  │   - Touch tooltip shows all 3 values                         │ │
│  │   - Zoom/pan gestures                                        │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
│  ┌──────────────────────────────────────────────────────────────┐ │
│  │ MonthlyComparisonChart (Year-over-Year)                      │ │
│  │ • Extends BaseChart                                          │ │
│  │ • Data: Map<int, List<MonthlyTrend>> (multiple years)        │ │
│  │ • Visualization: Grouped bars or multi-line                  │ │
│  │ • Features:                                                   │ │
│  │   - Compare 2+ years side-by-side                            │ │
│  │   - Color-coded per year                                     │ │
│  │   - Legend for year identification                           │ │
│  │   - Highlight growth/decline trends                          │ │
│  └──────────────────────────────────────────────────────────────┘ │
│                                                                    │
└───────────────────────────────────────────────────────────────────┘

Chart Theming (Dark Mode Support):
┌────────────────────────────────────────┐
│ ChartColors.getPrimaryColor(context)  │
│ • Light: Teal                          │
│ • Dark: Teal Accent                    │
│                                        │
│ ChartColors.getBackgroundColor(ctx)   │
│ • Light: White                         │
│ • Dark: Dark Grey                      │
│                                        │
│ ChartColors.getTextColor(context)     │
│ • Light: Black                         │
│ • Dark: White                          │
└────────────────────────────────────────┘
```

### 8.8 Complete Provider Dependency Graph (Reports)

```
                    ┌───────────────────────┐
                    │ supabaseClientProvider│
                    └───────────┬───────────┘
                                │
                                ▼
                    ┌───────────────────────┐
                    │supabaseServiceProvider│
                    └───────────┬───────────┘
                                │
                ┌───────────────┴───────────────┐
                │                               │
                ▼                               ▼
┌──────────────────────────┐      ┌──────────────────────────┐
│ reportFilterProvider     │      │ Existing Providers       │
│ (StateNotifierProvider)  │      │ (from original system)   │
│                          │      └──────────────────────────┘
│ State: ReportFilter {    │
│   startDate,             │
│   endDate,               │
│   quickFilter,           │
│   customerId,            │
│   paymentMode,           │
│   orderStatus            │
│ }                        │
└────────────┬─────────────┘
             │
             │ Watched by all report providers
             │
    ┌────────┼────────┬────────┬────────┬────────┬────────┐
    │        │        │        │        │        │        │
    ▼        ▼        ▼        ▼        ▼        ▼        ▼
┌─────────┐┌──────┐┌──────┐┌──────┐┌──────┐┌──────┐┌──────┐
│overview ││cust. ││pymt. ││trends││pymt  ││order ││high  │
│Report   ││Analy.││Analy.││      ││mode  ││status││Low   │
│Provider ││Prov. ││Prov. ││Prov. ││Dist. ││Dist. ││Months│
└─────────┘└──────┘└──────┘└──────┘└──────┘└──────┘└──────┘
    │        │        │        │        │        │        │
    └────────┴────────┴────────┴────────┴────────┴────────┘
                              │
                    Consumed by UI tabs:
                              │
              ┌───────────────┼───────────────┐
              │               │               │
              ▼               ▼               ▼
    ┌──────────────┐ ┌──────────────┐ ┌──────────────┐
    │ OverviewTab  │ │Customer-wise │ │ PaymentsTab  │
    │              │ │ Tab          │ │              │
    │ • 6 Metrics  │ │ • Table      │ │ • Timeline   │
    │ • 2 Charts   │ │ • Charts     │ │ • Line Chart │
    └──────────────┘ └──────────────┘ │ • Pie Chart  │
                                       └──────────────┘
                           ▼
                  ┌──────────────┐
                  │  TrendsTab   │
                  │              │
                  │ • Year select│
                  │ • Multi-line │
                  │ • High/Low   │
                  └──────────────┘
```

---

## 9. Performance & Optimization Strategy

### 9.1 Database Query Optimization

```
Optimization Techniques Applied:

1. Composite Indexes
   ┌────────────────────────────────────────┐
   │ CREATE INDEX idx_orders_user_date     │
   │   ON orders(user_id, order_date);     │
   │                                        │
   │ Benefits:                              │
   │ • Fast date range queries              │
   │ • Eliminates sequential scans          │
   │ • Used by overview & trends reports    │
   └────────────────────────────────────────┘

2. Partial Indexes (for common filters)
   ┌────────────────────────────────────────┐
   │ CREATE INDEX idx_orders_completed     │
   │   ON orders(user_id)                  │
   │   WHERE status = 'COMPLETED';         │
   │                                        │
   │ Benefits:                              │
   │ • Smaller index size                   │
   │ • Faster lookups for delivered orders  │
   │ • Used by status distribution charts   │
   └────────────────────────────────────────┘

3. Covering Indexes (include columns)
   ┌────────────────────────────────────────┐
   │ CREATE INDEX idx_payments_covering    │
   │   ON payments(user_id, payment_date,  │
   │                is_received)            │
   │   INCLUDE (amount, payment_mode);     │
   │                                        │
   │ Benefits:                              │
   │ • Index-only scans (no table access)   │
   │ • 10x faster for payment analytics     │
   └────────────────────────────────────────┘

4. Materialized Views (for heavy aggregations)
   ┌────────────────────────────────────────┐
   │ CREATE MATERIALIZED VIEW              │
   │   mv_customer_analytics AS            │
   │   SELECT * FROM v_customer_analytics; │
   │                                        │
   │ Refresh Strategy:                      │
   │ • Nightly cron job                     │
   │ • Or on-demand via trigger             │
   │                                        │
   │ Benefits:                              │
   │ • Pre-computed results                 │
   │ • < 50ms query time                    │
   │ • Scales to millions of rows           │
   └────────────────────────────────────────┘
```

### 9.2 Application-Level Caching

```
Provider Caching Strategy:

1. Auto-dispose with keepAlive
   ┌────────────────────────────────────────┐
   │ final overviewReportProvider =        │
   │   FutureProvider.autoDispose((ref) {  │
   │     ref.keepAlive();                  │
   │     Timer(5.minutes, () {             │
   │       ref.invalidateSelf();           │
   │     });                                │
   │     ...                                │
   │   });                                  │
   │                                        │
   │ Benefits:                              │
   │ • Cached for 5 minutes                 │
   │ • Auto-refresh after timeout           │
   │ • Manual refresh on filter change      │
   └────────────────────────────────────────┘

2. Pagination for Large Datasets
   ┌────────────────────────────────────────┐
   │ final customerAnalyticsPaginated =    │
   │   FutureProvider.family<..., int>(    │
   │     (ref, page) async {               │
   │       final offset = page * 50;       │
   │       return service.getCustomers(    │
   │         limit: 50,                    │
   │         offset: offset                │
   │       );                               │
   │     }                                  │
   │   );                                   │
   │                                        │
   │ Benefits:                              │
   │ • Loads 50 records at a time           │
   │ • Infinite scroll ready                │
   │ • Handles 100K+ customers              │
   └────────────────────────────────────────┘

3. Debounced Filter Updates
   ┌────────────────────────────────────────┐
   │ Timer? _debounce;                     │
   │                                        │
   │ void setCustomDateRange(...) {        │
   │   _debounce?.cancel();                │
   │   _debounce = Timer(500.ms, () {      │
   │     state = state.copyWith(...);      │
   │   });                                  │
   │ }                                      │
   │                                        │
   │ Benefits:                              │
   │ • Avoids excessive queries             │
   │ • Smooth user experience               │
   │ • Reduces server load                  │
   └────────────────────────────────────────┘
```

---

**Extended:** Sunday, January 18, 2026  
**Tool:** Cursor AI with Dart MCP & Supabase MCP  
**Module:** Advanced Reports & Analytics (Enterprise-Grade)
