# StitchUp Flutter Project - Comprehensive Architecture Analysis

**Generated:** Sunday, January 18, 2026  
**Analysis Tools:** Dart MCP, Supabase MCP, Cursor AI

---

## Executive Summary

StitchUp is a **production-ready tailoring management application** built with Flutter and Supabase, following **Clean Architecture** principles. The app is designed for tailors to manage customers, measurements, orders, and payments with robust multi-tenancy support through Row-Level Security (RLS).

### Key Highlights

- **Architecture Pattern:** Clean Architecture (3-layer separation)
- **State Management:** Riverpod with StateNotifiers and Providers
- **Backend:** Supabase (Auth, Database, RLS)
- **Database:** PostgreSQL with 9 tables + 5 SQL views
- **Security:** Row-Level Security (RLS) on all tables
- **Code Generation:** Freezed for immutable models
- **Multi-tenancy:** User-isolated data via RLS policies

---

## 1. Project Structure Analysis

### Folder Hierarchy

```
lib/
├── core/                      # Cross-cutting concerns
│   ├── config/               # App configuration (Supabase credentials)
│   ├── errors/               # Custom exception classes
│   ├── providers/            # Riverpod providers (state management)
│   ├── theme/                # Material Design 3 themes
│   └── utils/                # Utilities (logger, error messages)
├── data/                      # Data layer (external sources)
│   └── services/
│       └── supabase_service.dart  # Single source of truth for Supabase
├── domain/                    # Business logic layer
│   ├── config/
│   │   └── measurement_config.dart  # Dynamic form configurations
│   └── models/               # Freezed domain models
│       ├── customer.dart
│       ├── measurement.dart
│       ├── chudi_measurement.dart
│       ├── blouse_measurement.dart
│       ├── maxi_measurement.dart
│       ├── order.dart
│       ├── payment.dart
│       ├── profile.dart
│       └── settings.dart
├── ui/                        # Presentation layer
│   ├── screens/              # Feature screens
│   │   ├── auth/            # Login & Sign Up
│   │   ├── customers/       # Customer management
│   │   ├── home/            # Bottom nav container
│   │   ├── measurements/    # Measurement forms
│   │   ├── orders/          # Order management
│   │   ├── reports/         # Dashboard with analytics
│   │   └── settings/        # App settings
│   └── widgets/             # Reusable widgets
│       └── measurement_form_builder.dart  # Dynamic form generator
└── main.dart                 # App entry point
```

### Architectural Pattern: **Clean Architecture**

**Layer Separation:**

1. **Domain Layer** (Pure Dart, no dependencies)
   - Business entities (models)
   - Business rules (enums, validators)
   - Configuration-driven forms

2. **Data Layer** (External data sources)
   - SupabaseService as the single API gateway
   - Type-safe CRUD operations
   - Error handling and logging

3. **UI Layer** (Flutter widgets)
   - Screens and widgets
   - Riverpod for state management
   - User interactions

**Dependency Flow:** UI → Providers → SupabaseService → Supabase → PostgreSQL

---

## 2. App Startup Flow

### Initialization Sequence

```dart
main.dart
  ↓
1. WidgetsFlutterBinding.ensureInitialized()
  ↓
2. Supabase.initialize(url, anonKey)
  ↓
3. runApp(ProviderScope(child: StitchUpApp()))
  ↓
4. StitchUpApp (ConsumerWidget)
  ↓
5. Watch authStateProvider (StreamProvider)
  ↓
6. Watch settingsProvider (FutureProvider)
  ↓
7. Conditional Routing:
   - authState == null → LoginScreen
   - authState != null → HomeScreen
```

### Key Initialization Components

**1. Supabase Client Setup**

```dart
// main.dart
await Supabase.initialize(
  url: AppConfig.supabaseUrl,
  anonKey: AppConfig.supabaseAnonKey,
);
```

**2. Riverpod ProviderScope**

```dart
runApp(const ProviderScope(child: StitchUpApp()));
```

**3. Auth State Stream**

```dart
// core/providers/supabase_provider.dart
final authStateProvider = StreamProvider<User?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange.map((event) => event.session?.user);
});
```

**4. Settings-Driven Theme**

```dart
// Watches settingsProvider to apply:
// - Dark mode vs Light mode
// - Dynamic primary color
// - Material 3 design system
```

**5. Initial Route Decision**

```dart
home: authState.when(
  data: (user) => user == null ? LoginScreen() : HomeScreen(),
  loading: () => CircularProgressIndicator(),
  error: (e, st) => ErrorScreen(),
)
```

---

## 3. Supabase Integration Deep Dive

### Database Schema (9 Tables)

**Analyzed via Supabase MCP:**

| Table | RLS Enabled | Purpose | Key Relationships |
|-------|-------------|---------|-------------------|
| `profiles` | ✅ | User profile data | 1:1 with auth.users |
| `customers` | ✅ | Customer records | Owned by user_id |
| `measurements` | ✅ | Base measurement records | Belongs to customer |
| `chudi_measurements` | ✅ | Chudi-specific measurements | 1:1 with measurement |
| `blouse_measurements` | ✅ | Blouse-specific measurements | 1:1 with measurement |
| `maxi_measurements` | ✅ | Maxi-specific measurements | 1:1 with measurement |
| `orders` | ✅ | Order management | Belongs to customer |
| `payments` | ✅ | Payment tracking | Belongs to customer/order |
| `settings` | ✅ | User app settings | 1:1 with auth.users |

### SQL Views for Reports (5 Views)

**Analyzed via Supabase MCP:**

1. **v_order_summary** - Aggregated order statistics
2. **v_payment_summary** - Total received/pending amounts
3. **v_customer_report** - Customer-wise analytics
4. **v_date_payment_report** - Date-wise payment breakdown
5. **v_customer_delivery_summary** - Delivery tracking per customer

### Row-Level Security (RLS) Policies

**Example from migration:**

```sql
CREATE POLICY "User customers only"
ON customers
FOR ALL
USING (user_id = auth.uid());
```

**All tables follow this pattern:**
- Policy name: "User [table] only" or "[Table] owner access"
- Rule: `USING (user_id = auth.uid())`
- Effect: Users can only see/modify their own data

**Security Advantages:**
- Database-level enforcement (cannot be bypassed)
- No need for application-level filtering
- Multi-tenant by default
- Automatic data isolation

### Authentication Flow

**1. Sign Up**

```
User submits email/password
  ↓
SupabaseService.signUp()
  ↓
Supabase Auth creates user in auth.users
  ↓
Profile auto-creation (ensureProfileExists)
  ↓
authStateProvider updates
  ↓
Navigate to HomeScreen
```

**2. Sign In**

```
User submits credentials
  ↓
SupabaseService.signIn()
  ↓
Supabase validates & returns JWT
  ↓
Session stored automatically
  ↓
authStateProvider emits User
  ↓
Navigate to HomeScreen
```

**3. Session Persistence**

- Supabase automatically persists sessions in secure storage
- On app restart, session is restored
- authStateProvider emits user immediately
- No manual token management needed

**4. Sign Out**

```
User taps Sign Out
  ↓
SupabaseService.signOut()
  ↓
Supabase clears session
  ↓
authStateProvider emits null
  ↓
Navigate to LoginScreen
```

### Data Flow: UI → Supabase → Database

**Example: Creating a Customer**

```
CustomerFormSheet (UI)
  ↓
User fills form & taps Save
  ↓
customerListNotifierProvider.createCustomer(customer)
  ↓
CustomerListNotifier.createCustomer()
  ↓
SupabaseService.createCustomer()
  ↓
_client.from('customers').insert(data)
  ↓
Supabase applies RLS policy (auto-adds user_id = auth.uid())
  ↓
PostgreSQL inserts record
  ↓
Response returned with created customer
  ↓
CustomerListNotifier.loadCustomers() (refresh list)
  ↓
ref.invalidate(customersProvider) (invalidate cache)
  ↓
UI rebuilds with updated customer list
```

**Key Points:**
- `user_id` automatically set by RLS
- No manual user_id filtering in queries
- Type-safe model serialization (Freezed)
- Error handling at service layer

### Real-time Capabilities (Not Implemented Yet)

**Potential Future Enhancement:**

```dart
// Example: Listen to customer changes
final customerStream = supabase
  .from('customers')
  .stream(primaryKey: ['id'])
  .eq('user_id', userId);
```

**Use Cases:**
- Live order status updates
- Payment notifications
- Multi-device synchronization

---

## 4. State Management: Riverpod Architecture

### Provider Types Used

**1. Provider** (Read-only, dependency injection)

```dart
// Supabase client singleton
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

// Service layer singleton
final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseService(client);
});
```

**2. StreamProvider** (Real-time auth state)

```dart
final authStateProvider = StreamProvider<User?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange.map((event) => event.session?.user);
});
```

**3. FutureProvider** (Async data fetching)

```dart
final customersProvider = FutureProvider<List<Customer>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getCustomers();
});
```

**4. FutureProvider.family** (Parameterized async data)

```dart
final customerProvider = FutureProvider.family<Customer?, String>((ref, id) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getCustomer(id);
});
```

**5. StateNotifierProvider** (Complex state management)

```dart
final customerListNotifierProvider =
    StateNotifierProvider<CustomerListNotifier, AsyncValue<List<Customer>>>((ref) {
  final service = ref.watch(supabaseServiceProvider);
  return CustomerListNotifier(service, ref);
});
```

### State Lifecycle

**1. Provider Creation**
- Lazy instantiation (created when first watched)
- Dependency injection via `ref.watch()`

**2. State Updates**
- StateNotifiers manage mutable state
- `ref.invalidate()` forces provider refresh
- Automatic UI rebuild on state change

**3. Cache Management**
- Riverpod caches provider results
- `ref.invalidate()` clears cache
- Automatic cache invalidation on auth state change

**4. Error Handling**
- `AsyncValue` wraps results (data/loading/error)
- UI patterns: `.when()`, `.maybeWhen()`, `.map()`

### StateNotifier Pattern Example

```dart
class CustomerListNotifier extends StateNotifier<AsyncValue<List<Customer>>> {
  final SupabaseService _service;
  final Ref _ref;

  CustomerListNotifier(this._service, this._ref) : super(const AsyncValue.loading()) {
    loadCustomers();  // Auto-load on creation
  }

  Future<void> loadCustomers() async {
    state = const AsyncValue.loading();
    try {
      final customers = await _service.getCustomers();
      state = AsyncValue.data(customers);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createCustomer(Customer customer) async {
    try {
      await _service.createCustomer(customer);
      await loadCustomers();  // Reload list
      _ref.invalidate(customersProvider);  // Invalidate cache
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
```

**Benefits:**
- Centralized business logic
- Automatic loading/error states
- Cache invalidation control
- Testable (pure Dart class)

---

## 5. Feature Flow Examples

### Feature 1: Dashboard / Reports

**Screen:** `dashboard_screen.dart` (1437 lines)

**Data Sources:**

1. **Order Summary**
   - Provider: `orderSummaryProvider`
   - View: `v_order_summary`
   - Data: Total orders, delivered, in-progress

2. **Payment Summary**
   - Provider: `paymentSummaryProvider`
   - View: `v_payment_summary`
   - Data: Total received, pending amounts

3. **Customer Report**
   - Provider: `customerReportProvider`
   - View: `v_customer_report`
   - Data: Customer-wise analytics

4. **Date Payment Report**
   - Provider: `datePaymentReportProvider`
   - View: `v_date_payment_report`
   - Data: Date-wise payment breakdown

5. **Customer Delivery Summary**
   - Provider: `customerDeliverySummaryProvider`
   - View: `v_customer_delivery_summary`
   - Data: Delivery tracking

**Flow:**

```
DashboardScreen builds
  ↓
Watches 5 report providers
  ↓
Each provider calls SupabaseService method
  ↓
Service queries corresponding SQL view
  ↓
Views aggregate data (filtered by user_id via RLS)
  ↓
Data returned as Map<String, dynamic>
  ↓
UI displays cards, charts, lists
```

**UI Components:**
- Summary cards with statistics
- Payment breakdown charts
- Customer list with analytics
- Delivery calendar view

### Feature 2: Customer Management

**Screens:**
- `customer_list_screen.dart` - List view with search/filter
- `customer_detail_screen.dart` - Details with measurements/orders/payments
- `customer_form_sheet.dart` - Bottom sheet for create/edit

**Flow Diagram:**

```
CustomerListScreen
  ↓
Watches customerListNotifierProvider
  ↓
Displays list of customers (AsyncValue.when)
  ↓
User taps customer
  ↓
Navigate to CustomerDetailScreen
  ↓
Fetches customer data via customerProvider(id)
  ↓
Displays tabs: Info, Measurements, Orders, Payments
  ↓
User taps "Edit"
  ↓
Shows CustomerFormSheet (bottom sheet)
  ↓
User updates fields & saves
  ↓
customerListNotifierProvider.updateCustomer()
  ↓
SupabaseService.updateCustomer()
  ↓
Supabase updates record (RLS applied)
  ↓
List refreshes automatically
  ↓
Detail screen updates
```

**State Management:**
- `customerListNotifierProvider` - Manages list state
- `customerProvider(id)` - Fetches individual customer
- Automatic cache invalidation on updates

**Features:**
- Search customers by name/phone
- Slidable actions (edit/delete)
- Bottom sheet form for quick edits
- Related data tabs (measurements, orders, payments)

### Feature 3: Measurements

**Screens:**
- `add_measurement_screen.dart` - Dynamic form builder
- `view_measurement_screen.dart` - Read-only measurement display

**Dynamic Form System:**

```dart
// domain/config/measurement_config.dart
class MeasurementConfig {
  static List<MeasurementField> getChudiTopFields() => [
    MeasurementField(label: 'Top Length', required: true),
    MeasurementField(label: 'Chest', required: true),
    MeasurementField(label: 'Hip', required: false),
    // ... more fields
  ];
}
```

**Flow:**

```
AddMeasurementScreen
  ↓
User selects measurement type (Chudi/Blouse/Maxi)
  ↓
MeasurementFormBuilder generates form from config
  ↓
User fills measurements (top/pant sections)
  ↓
Form validates (required fields, numeric values)
  ↓
User taps "Save"
  ↓
Create Measurement record
  ↓
Create type-specific measurement (ChudiMeasurement, etc.)
  ↓
Both records saved to Supabase (transaction-like)
  ↓
Navigate back to customer detail
```

**Database Pattern:**
- Base `measurements` table (type, customer_id)
- Type-specific tables (chudi_measurements, blouse_measurements, maxi_measurements)
- 1:1 relationship via `measurement_id`

**Benefits:**
- Config-driven forms (no hardcoded fields)
- Easy to add new measurement types
- Type-safe models with Freezed
- Validation at UI and database levels

### Feature 4: Orders & Payments

**Order Flow:**

```
AddOrderScreen
  ↓
User selects customer
  ↓
Enters order date, delivery date
  ↓
Adds remarks (optional)
  ↓
Creates order (status: IN_PROGRESS)
  ↓
Can add payments immediately
  ↓
Order appears in OrderListScreen
  ↓
User can mark as COMPLETED
  ↓
Status update reflects in dashboard
```

**Payment Flow:**

```
Payment can be created:
1. From OrderListScreen (order-specific)
2. From CustomerDetailScreen (customer-specific)
3. From AddOrderScreen (inline)
  ↓
User enters:
- Amount
- Payment mode (CASH/UPI)
- Payment date
- Is received? (checkbox)
  ↓
Payment saved with customer_id + optional order_id
  ↓
Dashboard updates automatically (via SQL views)
```

**Enum Mapping:**

```dart
// domain/models/order.dart
enum OrderStatus {
  inProgress('IN_PROGRESS'),
  completed('COMPLETED');

  final String value;
  const OrderStatus(this.value);
}

// domain/models/payment.dart
enum PaymentMode {
  cash('CASH'),
  upi('UPI');

  final String value;
  const PaymentMode(this.value);
}
```

**Database Constraints:**
- Order status must be IN_PROGRESS or COMPLETED
- Payment mode must be CASH or UPI
- Amount must be > 0
- Cascading deletes (delete customer → delete orders → delete payments)

---

## 6. Dart MCP Usage

### How Dart MCP Enhances Development

**1. Code Analysis**

```bash
# Dart MCP analyze_files tool
- Detects syntax errors
- Identifies deprecated API usage
- Finds unused imports
- Reports type mismatches
```

**Example from analysis:**
- 64 deprecation warnings (`withOpacity` → use `withValues`)
- 60+ invalid `@JsonKey` annotations (constructor vs field)
- 6 unnecessary null comparisons
- 3 unused imports

**2. Widget Tree Inspection**

```dart
// get_widget_tree tool
- Visualize widget hierarchy at runtime
- Debug rendering issues
- Inspect widget properties
- Identify performance bottlenecks
```

**Use Case:**
- Debugging deep widget trees in `dashboard_screen.dart` (1437 lines)
- Finding which widget causes layout overflow
- Inspecting state propagation

**3. Active Location Tracking**

```dart
// get_active_location tool
- Current cursor position in file
- Symbol at cursor (class, method, variable)
- Scope information
```

**4. Code Navigation**

```dart
// resolve_workspace_symbol tool
- Find all references to a symbol
- Navigate to definitions
- Refactor safely
```

**Example:**
- Find all usages of `SupabaseService`
- Rename provider consistently
- Update model after schema change

**5. Hot Reload**

```dart
// hot_reload tool
- Instant UI updates during development
- Preserve app state
- Faster iteration cycle
```

**6. Testing**

```dart
// run_tests tool
- Run specific test files
- Watch mode for TDD
- Coverage reporting
```

### MCP-Driven Refactoring Example

**Scenario:** Rename `customersProvider` to `customerListProvider`

```bash
1. resolve_workspace_symbol("customersProvider")
   → Finds 12 usages across 5 files

2. For each file:
   - hover(symbol) to confirm type
   - Update reference
   - dart_format to maintain style

3. analyze_files() to verify no errors

4. run_tests() to ensure functionality
```

**Benefits:**
- Safe refactoring across large codebase
- No manual grep/find-replace needed
- Type-aware symbol resolution
- Automatic formatting

### MCP for Architecture Consistency

**1. Schema Inspection**

```dart
// Via Supabase MCP
list_tables() → Verify all tables have RLS
execute_sql("SHOW POLICIES") → Audit security
```

**2. Database-Model Sync**

```dart
// Ensure Dart models match database schema
1. list_tables() → Get column definitions
2. Read model files
3. Compare field names, types, constraints
4. Generate model updates if needed
```

**3. Migration Validation**

```dart
// Before deploying migration
1. execute_sql(migration_sql) in dev branch
2. Verify data integrity
3. Test app against new schema
4. apply_migration() to production
```

---

## 7. Error Handling & Logging

### Error Handling Strategy

**1. Custom Exceptions**

```dart
// core/errors/app_exception.dart
abstract class AppException implements Exception {
  final String message;
  final Object? originalError;
  final StackTrace? stackTrace;

  const AppException(this.message, {this.originalError, this.stackTrace});
}

class AuthenticationException extends AppException { ... }
class DataException extends AppException { ... }
class NetworkException extends AppException { ... }
```

**2. Service Layer Error Handling**

```dart
// data/services/supabase_service.dart
Future<Customer> createCustomer(Customer customer) async {
  try {
    final response = await _client.from('customers').insert(data).select().single();
    return Customer.fromJson(response);
  } catch (e, stackTrace) {
    AppLogger.e('Failed to create customer', e, stackTrace);
    throw DataException('Failed to create customer', originalError: e, stackTrace: stackTrace);
  }
}
```

**3. Provider Error State**

```dart
// AsyncValue handles errors automatically
state = AsyncValue.error(e, stack);

// UI displays error
customersAsync.when(
  data: (customers) => ListView(...),
  loading: () => CircularProgressIndicator(),
  error: (error, stack) => ErrorWidget(error),
)
```

**4. User-Friendly Error Messages**

```dart
// core/utils/error_messages.dart
class ErrorMessages {
  static String handleAndLog(Object error, {StackTrace? stackTrace, String? context}) {
    if (error is AuthException) return 'Invalid email or password';
    if (error is PostgrestException) return 'Database error: ${error.message}';
    return 'An unexpected error occurred';
  }
}
```

### Logging System

**1. Logger Configuration**

```dart
// core/utils/logger.dart
import 'package:logger/logger.dart';

class AppLogger {
  static final _logger = Logger(
    printer: PrettyPrinter(methodCount: 0, errorMethodCount: 5),
  );

  static void d(String message) => _logger.d(message);
  static void i(String message) => _logger.i(message);
  static void w(String message, [Object? error, StackTrace? stackTrace]) => _logger.w(message, error: error, stackTrace: stackTrace);
  static void e(String message, [Object? error, StackTrace? stackTrace]) => _logger.e(message, error: error, stackTrace: stackTrace);
}
```

**2. Logging Throughout App**

```dart
// main.dart
AppLogger.i('🚀 Starting StitchUp application...');
AppLogger.d('✅ Flutter binding initialized');
AppLogger.i('🔐 Initializing Supabase...');
AppLogger.i('✅ Supabase initialized successfully');

// Auth state changes
AppLogger.i('👤 Auth state: Authenticated (user@example.com)');

// Settings changes
AppLogger.d('⚙️ Settings loaded: darkMode=true, primaryColor=blue');

// Navigation
AppLogger.i('🔐 Navigating to LoginScreen');
AppLogger.i('🏠 Navigating to HomeScreen');
```

**3. Error Logging**

```dart
AppLogger.e('❌ Failed to create customer', e, stackTrace);
AppLogger.w('⚠️ Using default theme due to error', error, stack);
```

**Benefits:**
- Consistent logging format
- Emoji indicators for quick scanning
- Stack traces for errors
- Context-aware messages

---

## 8. Testing Strategy

### Current Testing Status

**Widget Test:**
- `test/widget_test.dart` exists (Flutter default)
- **Recommendation:** Expand widget tests for custom components

### Recommended Testing Layers

**1. Unit Tests (Domain Models)**

```dart
// test/domain/models/customer_test.dart
void main() {
  test('Customer.fromJson should parse correctly', () {
    final json = {'id': 'uuid', 'name': 'John', 'phone': '1234567890'};
    final customer = Customer.fromJson(json);
    expect(customer.name, 'John');
  });

  test('Customer.toJson should serialize correctly', () {
    final customer = Customer(id: 'uuid', name: 'John', phone: '1234567890');
    final json = customer.toJson();
    expect(json['name'], 'John');
  });
}
```

**2. Service Tests (SupabaseService)**

```dart
// test/data/services/supabase_service_test.dart
void main() {
  late SupabaseClient mockClient;
  late SupabaseService service;

  setUp(() {
    mockClient = MockSupabaseClient();
    service = SupabaseService(mockClient);
  });

  test('createCustomer should insert and return customer', () async {
    // Mock Supabase response
    when(mockClient.from('customers').insert(any).select().single())
        .thenAnswer((_) async => {'id': 'uuid', 'name': 'John'});

    final customer = Customer(name: 'John', phone: '1234567890');
    final result = await service.createCustomer(customer);

    expect(result.name, 'John');
  });
}
```

**3. Provider Tests (Riverpod)**

```dart
// test/core/providers/customer_providers_test.dart
void main() {
  test('customerListNotifierProvider should load customers', () async {
    final container = ProviderContainer(
      overrides: [
        supabaseServiceProvider.overrideWithValue(MockSupabaseService()),
      ],
    );

    final notifier = container.read(customerListNotifierProvider.notifier);
    await notifier.loadCustomers();

    final state = container.read(customerListNotifierProvider);
    expect(state.hasValue, true);
  });
}
```

**4. Widget Tests (UI)**

```dart
// test/ui/screens/auth/login_screen_test.dart
void main() {
  testWidgets('LoginScreen should display email and password fields', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: LoginScreen()),
      ),
    );

    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Sign In'), findsOneWidget);
  });
}
```

**5. Integration Tests (E2E)**

```dart
// integration_test/app_test.dart
void main() {
  testWidgets('User can sign in and view customers', (tester) async {
    await tester.pumpWidget(MyApp());

    // Enter credentials
    await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'password');

    // Sign in
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Verify home screen
    expect(find.text('Dashboard'), findsOneWidget);
  });
}
```

### Testing Best Practices

1. **Test Pyramid:**
   - Many unit tests (fast, isolated)
   - Some integration tests (service + provider)
   - Few widget tests (UI components)
   - Very few E2E tests (critical user flows)

2. **Mocking:**
   - Mock SupabaseClient for service tests
   - Mock SupabaseService for provider tests
   - Use Riverpod's `overrideWithValue` for DI

3. **Coverage Goals:**
   - Domain models: 90%+
   - Services: 80%+
   - Providers: 70%+
   - Widgets: 60%+

4. **CI/CD Integration:**
   - Run tests on every commit
   - Enforce minimum coverage
   - Test migrations in dev environment

---

## 9. Offline Support & Caching

### Current State: **Not Implemented**

### Recommended Architecture

**1. Local Database (Drift/Hive)**

```dart
// Add drift for SQLite local storage
dependencies:
  drift: ^2.0.0
  sqlite3_flutter_libs: ^0.5.0
```

**2. Caching Strategy**

```dart
class CachedSupabaseService extends SupabaseService {
  final Database _localDb;

  @override
  Future<List<Customer>> getCustomers() async {
    try {
      // Try fetching from Supabase
      final customers = await super.getCustomers();
      // Cache locally
      await _localDb.saveCustomers(customers);
      return customers;
    } catch (e) {
      // Fallback to local cache
      return await _localDb.getCustomers();
    }
  }
}
```

**3. Sync Strategy**

```dart
class SyncService {
  Future<void> syncPendingChanges() async {
    // Get pending local changes
    final pendingCustomers = await _localDb.getPendingCustomers();

    // Push to Supabase
    for (final customer in pendingCustomers) {
      try {
        await _supabase.createCustomer(customer);
        await _localDb.markAsSynced(customer.id);
      } catch (e) {
        // Keep pending for next sync
      }
    }
  }
}
```

**4. Conflict Resolution**

```dart
// Use `updated_at` timestamp for conflict resolution
if (localCustomer.updatedAt > remoteCustomer.updatedAt) {
  // Push local changes
  await _supabase.updateCustomer(localCustomer);
} else {
  // Pull remote changes
  await _localDb.updateCustomer(remoteCustomer);
}
```

**Benefits:**
- Offline access to data
- Faster app startup
- Reduced network requests
- Better user experience on poor networks

---

## 10. Best Practice Recommendations

### Architectural Improvements

**1. Repository Pattern (Optional)**

```dart
// Currently: UI → Provider → Service → Supabase
// Proposed: UI → Provider → Repository → Service → Supabase

abstract class CustomerRepository {
  Future<List<Customer>> getCustomers();
  Future<Customer> createCustomer(Customer customer);
}

class CustomerRepositoryImpl implements CustomerRepository {
  final SupabaseService _supabase;
  final LocalDatabase _localDb;

  @override
  Future<List<Customer>> getCustomers() async {
    try {
      final customers = await _supabase.getCustomers();
      await _localDb.cacheCustomers(customers);
      return customers;
    } catch (e) {
      return await _localDb.getCachedCustomers();
    }
  }
}
```

**Benefits:**
- Abstraction layer for data sources
- Easier to add caching/offline support
- Testable with mock repositories

**2. Use Cases (Optional)**

```dart
// Business logic extraction from providers
class CreateCustomerUseCase {
  final CustomerRepository _repository;
  final ValidationService _validator;

  Future<Result<Customer>> execute(Customer customer) async {
    // Validate
    final validation = _validator.validateCustomer(customer);
    if (!validation.isValid) {
      return Result.error(validation.error);
    }

    // Create
    try {
      final created = await _repository.createCustomer(customer);
      return Result.success(created);
    } catch (e) {
      return Result.error(e);
    }
  }
}
```

**Benefits:**
- Encapsulated business logic
- Reusable across providers
- Easier to test independently

### Code Quality Improvements

**1. Fix Linter Warnings**

```dart
// Current: 64 deprecation warnings
color.withOpacity(0.1)

// Fix: Use withValues()
color.withValues(alpha: 0.1)

// Current: 60+ invalid @JsonKey on constructors
@freezed
class Customer with _$Customer {
  @JsonKey(name: 'user_id')  // ❌ Invalid on constructor
  const factory Customer(...) = _Customer;
}

// Fix: Move to parameters
@freezed
class Customer with _$Customer {
  const factory Customer({
    @JsonKey(name: 'user_id') required String userId,
  }) = _Customer;
}
```

**2. Remove Unused Imports**

```dart
// core/providers/report_providers.dart
import '../../data/services/supabase_service.dart';  // ❌ Unused
```

**3. Type Annotations**

```dart
// customer_detail_screen.dart
var customer;  // ❌ No type

// Fix:
Customer? customer;  // ✅ Explicit type
```

### Folder Restructuring (Minimal Changes Needed)

**Current structure is already good!** Minor suggestions:

**1. Separate Utilities**

```
lib/core/utils/
├── logger.dart
├── error_messages.dart
├── validators.dart        # Add: Form validators
├── formatters.dart        # Add: Date/currency formatters
└── constants.dart         # Add: App-wide constants
```

**2. Shared Widgets**

```
lib/ui/widgets/
├── measurement_form_builder.dart
├── empty_state_widget.dart      # Add: Reusable empty state
├── error_widget.dart            # Add: Reusable error display
├── loading_widget.dart          # Add: Reusable loading indicator
└── stat_card.dart               # Add: Reusable stat card
```

**3. Feature-Based Organization (Alternative)**

```dart
// Optional: Group by feature instead of layer
lib/features/
├── auth/
│   ├── data/
│   ├── domain/
│   └── ui/
├── customers/
│   ├── data/
│   ├── domain/
│   └── ui/
└── orders/
    ├── data/
    ├── domain/
    └── ui/
```

**Pros:**
- Feature isolation
- Easier to find related code
- Better for large teams

**Cons:**
- More complex structure
- Potential duplication
- Harder to share code across features

**Recommendation:** Keep current structure unless team grows significantly.

### Naming Conventions

**Current naming is consistent!** Continue following:

1. **Files:** `snake_case.dart`
2. **Classes:** `PascalCase`
3. **Variables:** `camelCase`
4. **Constants:** `camelCase` or `SCREAMING_SNAKE_CASE`
5. **Providers:** `[name]Provider` or `[name]NotifierProvider`
6. **Models:** `PascalCase` (e.g., `Customer`, `Order`)
7. **Enums:** `PascalCase` with lowercase values (e.g., `OrderStatus.inProgress`)

### Scalability Recommendations

**1. Pagination**

```dart
// For large customer lists
Future<PaginatedResponse<Customer>> getCustomers({
  required int page,
  required int pageSize,
}) async {
  final response = await _client
      .from('customers')
      .select()
      .range(page * pageSize, (page + 1) * pageSize - 1);
  
  return PaginatedResponse(
    data: (response as List).map((e) => Customer.fromJson(e)).toList(),
    hasMore: response.length == pageSize,
  );
}
```

**2. Search Optimization**

```dart
// Use database indexes + ILIKE for fast search
final response = await _client
    .from('customers')
    .select()
    .ilike('name', '%$searchQuery%')
    .limit(20);
```

**3. Image Storage (Future)**

```dart
// Use Supabase Storage for measurement photos
final path = await Supabase.instance.client.storage
    .from('measurements')
    .upload('$customerId/$measurementId.jpg', imageFile);

// Store path in measurement record
```

**4. Batch Operations**

```dart
// Create multiple measurements at once
Future<void> createMeasurementBatch(List<Measurement> measurements) async {
  final response = await _client
      .from('measurements')
      .insert(measurements.map((m) => m.toJson()).toList());
}
```

**5. Background Sync**

```dart
// Use WorkManager for periodic sync
import 'package:workmanager/workmanager.dart';

void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    await SyncService().syncPendingChanges();
    return true;
  });
}
```

### Maintainability Suggestions

**1. Configuration Management**

```dart
// Move hardcoded values to config
class AppConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  
  // Add more configs
  static const int paginationPageSize = 20;
  static const Duration cacheExpiration = Duration(hours: 1);
  static const int maxRetries = 3;
}
```

**2. Feature Flags**

```dart
class FeatureFlags {
  static const bool enableOfflineMode = false;
  static const bool enableRealtime = false;
  static const bool enableAnalytics = false;
}
```

**3. Documentation**

```dart
/// Creates a new customer in the database.
///
/// This method automatically sets the [userId] from the current authenticated user.
/// The customer's [joinedDate] defaults to today if not provided.
///
/// Throws [DataException] if the creation fails.
///
/// Example:
/// ```dart
/// final customer = Customer(name: 'John Doe', phone: '1234567890');
/// final created = await service.createCustomer(customer);
/// ```
Future<Customer> createCustomer(Customer customer) async { ... }
```

**4. Code Generation**

```dart
// Already using Freezed, continue with:
flutter pub run build_runner build --delete-conflicting-outputs

// Or watch mode during development:
flutter pub run build_runner watch
```

**5. Error Tracking (Future)**

```dart
// Add Sentry for production error tracking
import 'package:sentry_flutter/sentry_flutter.dart';

await SentryFlutter.init(
  (options) => options.dsn = 'YOUR_DSN',
  appRunner: () => runApp(MyApp()),
);
```

---

## 11. Performance Optimizations

### Database Level

**Already Implemented:**
- ✅ Indexes on foreign keys
- ✅ Indexes on frequently queried columns
- ✅ SQL views for aggregations
- ✅ RLS policies optimized

**Future Enhancements:**

```sql
-- Add composite indexes for common queries
CREATE INDEX idx_orders_user_status ON orders(user_id, status);
CREATE INDEX idx_payments_user_received ON payments(user_id, is_received);

-- Add partial indexes for specific filters
CREATE INDEX idx_pending_orders ON orders(user_id) WHERE status = 'IN_PROGRESS';
```

### Application Level

**Already Implemented:**
- ✅ Riverpod caching
- ✅ Lazy provider initialization
- ✅ Efficient list rendering

**Recommendations:**

**1. List Optimization**

```dart
// Use ListView.builder for large lists
ListView.builder(
  itemCount: customers.length,
  itemBuilder: (context, index) => CustomerTile(customers[index]),
)

// Add keys for efficient updates
ListView.builder(
  itemCount: customers.length,
  itemBuilder: (context, index) {
    final customer = customers[index];
    return CustomerTile(key: ValueKey(customer.id), customer: customer);
  },
)
```

**2. Image Optimization (Future)**

```dart
// Use cached_network_image for customer photos
CachedNetworkImage(
  imageUrl: customer.photoUrl,
  placeholder: (context, url) => CircularProgressIndicator(),
  errorWidget: (context, url, error) => Icon(Icons.person),
  memCacheHeight: 200,  // Limit memory usage
)
```

**3. Debounced Search**

```dart
// Avoid excessive API calls during search typing
Timer? _debounce;

void _onSearchChanged(String query) {
  _debounce?.cancel();
  _debounce = Timer(const Duration(milliseconds: 500), () {
    _performSearch(query);
  });
}
```

**4. Selective Rebuilds**

```dart
// Use Consumer instead of ConsumerWidget for granular rebuilds
Consumer(
  builder: (context, ref, child) {
    final customers = ref.watch(customersProvider);
    return ListView(...);
  },
)
```

**5. Compute for Heavy Operations**

```dart
// Move heavy computations to background isolate
final sortedCustomers = await compute(sortCustomers, customers);

List<Customer> sortCustomers(List<Customer> customers) {
  return customers..sort((a, b) => a.name.compareTo(b.name));
}
```

---

## 12. Security Best Practices

### Already Implemented

✅ **Row-Level Security (RLS)** on all tables
✅ **JWT-based authentication** via Supabase Auth
✅ **Secure session management** (automatic token refresh)
✅ **No exposed credentials** in client code (only anon key)
✅ **Cascade deletes** for data integrity

### Additional Recommendations

**1. Environment Variables**

```dart
// Move credentials to .env file
// pubspec.yaml
dependencies:
  flutter_dotenv: ^5.0.0

// .env
SUPABASE_URL=https://xxx.supabase.co
SUPABASE_ANON_KEY=xxx

// Load in main.dart
await dotenv.load();
final url = dotenv.env['SUPABASE_URL']!;
```

**2. Validate Input**

```dart
class CustomerValidator {
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.length > 100) {
      return 'Name too long';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone is required';
    }
    if (!RegExp(r'^\d{10}$').hasMatch(value)) {
      return 'Invalid phone number';
    }
    return null;
  }
}
```

**3. Rate Limiting (Database Level)**

```sql
-- Supabase supports rate limiting via policies
ALTER TABLE customers
  SET (autovacuum_vacuum_scale_factor = 0.01);  -- Aggressive cleanup

-- Or use Supabase Dashboard to set rate limits
```

**4. Audit Logging**

```sql
-- Create audit log table
CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  table_name TEXT NOT NULL,
  action TEXT NOT NULL,
  old_data JSONB,
  new_data JSONB,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Create trigger function
CREATE OR REPLACE FUNCTION log_changes()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO audit_logs (user_id, table_name, action, old_data, new_data)
  VALUES (auth.uid(), TG_TABLE_NAME, TG_OP, row_to_json(OLD), row_to_json(NEW));
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Add to tables
CREATE TRIGGER audit_customers
  AFTER INSERT OR UPDATE OR DELETE ON customers
  FOR EACH ROW EXECUTE FUNCTION log_changes();
```

---

## 13. MCP-Powered Development Workflow

### Typical Development Session with MCP

**1. Morning: Check Project Health**

```bash
# Dart MCP
analyze_files() → Review any new warnings
get_runtime_errors() → Check for crashes

# Supabase MCP
get_advisors() → Review database performance recommendations
get_logs(level: "error") → Check for Supabase errors
```

**2. Feature Development: Add New Measurement Type**

```bash
# Step 1: Schema Changes
list_tables() → Review current measurements tables
apply_migration("add_gown_measurements.sql")

# Step 2: Generate Dart Model
execute_sql("DESCRIBE gown_measurements") → Get columns
# Create gown_measurement.dart model

# Step 3: Code Generation
pub("build_runner build --delete-conflicting-outputs")

# Step 4: Analysis
analyze_files() → Ensure no errors
dart_format() → Format new code

# Step 5: Testing
run_tests(testPath: "test/domain/models/gown_measurement_test.dart")

# Step 6: Hot Reload
hot_reload() → See changes in running app
```

**3. Refactoring: Rename Provider**

```bash
# Step 1: Find All Usages
resolve_workspace_symbol("customersProvider") → Get all references

# Step 2: Rename in Each File
# For each file:
hover(symbol) → Verify it's the right symbol
# Update to new name

# Step 3: Validate
analyze_files() → Ensure no errors
run_tests() → Ensure functionality unchanged

# Step 4: Format
dart_format() → Clean up formatting
```

**4. Database Investigation**

```bash
# Performance Issue: Slow customer list
execute_sql("EXPLAIN ANALYZE SELECT * FROM customers WHERE user_id = 'xxx'")

# Check if index is used
execute_sql("SELECT * FROM pg_indexes WHERE tablename = 'customers'")

# Add index if needed
apply_migration("add_customer_name_index.sql")

# Verify improvement
get_advisors() → Check recommendations
```

**5. Deployment Preparation**

```bash
# Pre-deployment checks
analyze_files() → Ensure no critical warnings
run_tests() → Full test suite passes

# Database checks
list_migrations() → Verify all migrations applied
execute_sql("SELECT COUNT(*) FROM customers") → Sanity check data

# Create branch for testing
create_branch(name: "test-v1.1")

# Merge to main after testing
merge_branch(source: "test-v1.1", target: "main")
```

### MCP Integration in IDE (Cursor)

**1. Context-Aware Suggestions**

```dart
// Typing: "Create a new provider for orders"
// MCP suggests:
final ordersProvider = FutureProvider<List<Order>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getOrders();
});
```

**2. Schema-Aware Code Generation**

```dart
// MCP reads database schema via list_tables()
// Generates matching Dart model:

@freezed
class Order with _$Order {
  const factory Order({
    required String id,
    required String userId,
    required String customerId,
    DateTime? orderDate,
    DateTime? deliveryDate,
    required OrderStatus status,
    String? remarks,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}
```

**3. Intelligent Error Resolution**

```dart
// Error: Type mismatch in orderDate
// MCP suggests:
// 1. Change Dart type from String to DateTime
// 2. Update JSON converter
// 3. Fix database query
```

---

## 14. Future Enhancements Roadmap

### Phase 1: Core Improvements (1-2 months)

1. **Fix All Linter Warnings**
   - Update deprecated API usage
   - Fix invalid annotations
   - Remove unused imports

2. **Comprehensive Testing**
   - Unit tests for all models
   - Service layer tests
   - Provider tests
   - Critical widget tests

3. **Offline Support**
   - Implement local database (Drift)
   - Add caching layer
   - Build sync mechanism

4. **Performance Optimization**
   - Add pagination
   - Optimize large lists
   - Debounced search

### Phase 2: Feature Expansion (2-4 months)

1. **Real-time Updates**
   - Supabase Realtime subscriptions
   - Live order status updates
   - Multi-device sync

2. **File Storage**
   - Measurement photos
   - Customer images
   - Order attachments

3. **Advanced Reporting**
   - Charts and graphs (fl_chart)
   - Export to PDF/Excel
   - Custom date range filters

4. **Notifications**
   - Delivery reminders
   - Payment due alerts
   - Order status changes

### Phase 3: Advanced Features (4-6 months)

1. **Multi-language Support**
   - i18n implementation
   - RTL support
   - Localized date/currency formats

2. **Backup & Restore**
   - Export all data
   - Import from file
   - Cloud backup

3. **Inventory Management**
   - Fabric tracking
   - Accessories management
   - Low stock alerts

4. **Staff Management**
   - Multiple user roles
   - Permission system
   - Task assignment

### Phase 4: Business Intelligence (6+ months)

1. **Analytics Dashboard**
   - Revenue trends
   - Customer retention
   - Popular measurement types

2. **Predictive Features**
   - Delivery time estimation
   - Revenue forecasting
   - Customer churn prediction

3. **Integration APIs**
   - Accounting software integration
   - Payment gateway integration
   - SMS/Email notifications

4. **Mobile App Optimization**
   - Reduce app size
   - Improve startup time
   - Battery optimization

---

## 15. Conclusion

### Project Health: **Excellent** ✅

**Strengths:**

1. ✅ **Clean Architecture** - Well-separated layers
2. ✅ **Security-First** - RLS on all tables
3. ✅ **Type Safety** - Freezed models throughout
4. ✅ **State Management** - Proper Riverpod usage
5. ✅ **Scalable Database** - Indexed, normalized schema
6. ✅ **Production-Ready** - Error handling, logging, user feedback

**Areas for Improvement:**

1. ⚠️ Fix linter warnings (deprecated APIs, invalid annotations)
2. ⚠️ Add comprehensive tests
3. ⚠️ Implement offline support
4. ⚠️ Add pagination for large lists
5. ⚠️ Document complex business logic

### Key Takeaways

**Architecture Flow:**

```
main.dart
  ↓
ProviderScope
  ↓
[Auth Check]
  ↓
LoginScreen OR HomeScreen
  ↓
[Feature Screens]
  ↓
[Watch Providers]
  ↓
SupabaseService
  ↓
Supabase Client
  ↓
[RLS Applied]
  ↓
PostgreSQL Database
```

**Data Flow:**

```
User Action (UI)
  ↓
Provider Method (State Management)
  ↓
SupabaseService Method (Data Layer)
  ↓
Supabase Client Query (Network)
  ↓
RLS Policy Check (Security)
  ↓
PostgreSQL Execution (Database)
  ↓
Response (JSON)
  ↓
Model Deserialization (Freezed)
  ↓
Provider State Update (Riverpod)
  ↓
UI Rebuild (Flutter)
```

### MCP Tools Usage Summary

**Dart MCP:**
- `analyze_files` - Code quality checks
- `get_widget_tree` - UI debugging
- `hot_reload` - Fast iteration
- `run_tests` - Automated testing
- `dart_format` - Code formatting

**Supabase MCP:**
- `list_tables` - Schema inspection
- `execute_sql` - Data queries
- `apply_migration` - Database updates
- `get_advisors` - Performance recommendations
- `get_logs` - Error monitoring

### Final Recommendation

**This is a well-architected, production-ready application.** The codebase follows Flutter and Clean Architecture best practices. The primary focus for the next iteration should be:

1. **Code Quality:** Fix linter warnings
2. **Testing:** Add comprehensive test coverage
3. **Offline:** Implement caching and offline support
4. **Performance:** Add pagination and optimize lists

Continue leveraging Dart MCP and Supabase MCP for efficient development, refactoring, and database management.

---

**Document Maintained By:** Cursor AI with Dart MCP & Supabase MCP  
**Last Updated:** Sunday, January 18, 2026  
**Version:** 1.0
