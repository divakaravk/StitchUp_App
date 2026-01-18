# StitchUp - Quick Reference Guide

## 📱 Project Overview

**StitchUp** is a Flutter-based tailoring management app with Supabase backend, following Clean Architecture principles.

### Tech Stack

| Component | Technology | Version |
|-----------|-----------|---------|
| Frontend | Flutter | SDK ^3.9.2 |
| State Management | Riverpod | ^2.6.1 |
| Backend | Supabase | ^2.8.0 |
| Database | PostgreSQL | (via Supabase) |
| Code Generation | Freezed | ^2.5.7 |
| Models | json_serializable | ^6.8.0 |

---

## 📂 Project Structure

```
lib/
├── core/                   # Cross-cutting concerns
│   ├── config/            # App configuration (Supabase creds)
│   ├── errors/            # Custom exceptions
│   ├── providers/         # Riverpod providers (DI)
│   ├── theme/             # Material Design 3 themes
│   └── utils/             # Logger, error messages
├── data/                  # External data sources
│   └── services/
│       └── supabase_service.dart  # Single source of truth
├── domain/                # Business logic
│   ├── config/           # Measurement field configs
│   └── models/           # Freezed domain models
└── ui/                   # Presentation layer
    ├── screens/          # Feature screens
    └── widgets/          # Reusable components
```

---

## 🚀 Common Commands

### Development

```bash
# Run app
flutter run

# Hot reload (or use Dart MCP hot_reload)
# Press 'r' in terminal

# Analyze code
flutter analyze
# Or use Dart MCP: analyze_files()

# Format code
dart format .
# Or use Dart MCP: dart_format()
```

### Code Generation (Freezed Models)

```bash
# Generate once
flutter pub run build_runner build --delete-conflicting-outputs

# Watch mode (auto-regenerate on changes)
flutter pub run build_runner watch
```

### Testing

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/domain/models/customer_test.dart

# Run with coverage
flutter test --coverage

# Or use Dart MCP: run_tests(testPath: "...")
```

### Supabase (via Supabase MCP)

```bash
# List all tables
list_tables(schemas: ["public"])

# Execute SQL query
execute_sql(query: "SELECT * FROM customers LIMIT 10")

# Apply migration
apply_migration(migration_file: "001_new_feature.sql")

# Get performance advisors
get_advisors()

# View logs
get_logs(level: "error")
```

---

## 🔑 Key Files

| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry point, initialization |
| `lib/data/services/supabase_service.dart` | All Supabase operations |
| `lib/core/providers/supabase_provider.dart` | Auth & service providers |
| `lib/core/config/app_config.dart` | Supabase credentials |
| `lib/domain/config/measurement_config.dart` | Dynamic form configs |
| `supabase/migrations/001_initial_schema.sql` | Database schema |

---

## 🔐 Authentication Flow

### Sign Up

```dart
final service = ref.read(supabaseServiceProvider);
await service.signUp(email, password);
// Profile auto-created via ensureProfileExists()
```

### Sign In

```dart
final service = ref.read(supabaseServiceProvider);
await service.signIn(email, password);
// authStateProvider automatically updates
// Navigate to HomeScreen
```

### Sign Out

```dart
final service = ref.read(supabaseServiceProvider);
await service.signOut();
// authStateProvider emits null
// Navigate to LoginScreen
```

### Check Auth State

```dart
final authState = ref.watch(authStateProvider);
authState.when(
  data: (user) => user != null ? HomeScreen() : LoginScreen(),
  loading: () => CircularProgressIndicator(),
  error: (e, st) => ErrorScreen(error: e),
);
```

---

## 📊 Data Operations (CRUD)

### Create

```dart
// 1. Create model
final customer = Customer(
  id: uuid.v4(),
  userId: currentUser.id,
  name: 'John Doe',
  phone: '1234567890',
);

// 2. Call notifier
await ref.read(customerListNotifierProvider.notifier)
    .createCustomer(customer);

// 3. UI automatically rebuilds
```

### Read (List)

```dart
final customersAsync = ref.watch(customersProvider);

customersAsync.when(
  data: (customers) => ListView.builder(
    itemCount: customers.length,
    itemBuilder: (context, index) => CustomerTile(customers[index]),
  ),
  loading: () => CircularProgressIndicator(),
  error: (e, st) => ErrorWidget(e),
);
```

### Read (Single)

```dart
final customerAsync = ref.watch(customerProvider(customerId));

customerAsync.when(
  data: (customer) => customer != null
      ? CustomerDetails(customer)
      : Text('Customer not found'),
  loading: () => CircularProgressIndicator(),
  error: (e, st) => ErrorWidget(e),
);
```

### Update

```dart
final updatedCustomer = customer.copyWith(name: 'New Name');

await ref.read(customerListNotifierProvider.notifier)
    .updateCustomer(updatedCustomer);
```

### Delete

```dart
await ref.read(customerListNotifierProvider.notifier)
    .deleteCustomer(customerId);
```

---

## 🎨 State Management Patterns

### Provider (Read-only, Dependency Injection)

```dart
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});
```

### FutureProvider (Async data fetching)

```dart
final customersProvider = FutureProvider<List<Customer>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return await service.getCustomers();
});
```

### StreamProvider (Real-time streams)

```dart
final authStateProvider = StreamProvider<User?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange.map((event) => event.session?.user);
});
```

### StateNotifierProvider (Complex state management)

```dart
final customerListNotifierProvider =
    StateNotifierProvider<CustomerListNotifier, AsyncValue<List<Customer>>>((ref) {
  final service = ref.watch(supabaseServiceProvider);
  return CustomerListNotifier(service, ref);
});

class CustomerListNotifier extends StateNotifier<AsyncValue<List<Customer>>> {
  // ... CRUD methods
}
```

### Watching Providers in UI

```dart
// Watch (rebuilds on change)
final customers = ref.watch(customersProvider);

// Read (one-time access, no rebuild)
final service = ref.read(supabaseServiceProvider);

// Listen (execute callback on change)
ref.listen(authStateProvider, (prev, next) {
  if (next.value == null) {
    Navigator.pushReplacementNamed(context, '/login');
  }
});
```

---

## 🗄️ Database Schema

### Tables

| Table | Purpose | RLS | Key Columns |
|-------|---------|-----|-------------|
| `profiles` | User profile | ✅ | id, name, phone |
| `customers` | Customer records | ✅ | id, user_id, name, phone |
| `measurements` | Base measurements | ✅ | id, user_id, customer_id, type |
| `chudi_measurements` | Chudi-specific | ✅ | id, measurement_id, top_length, chest, ... |
| `blouse_measurements` | Blouse-specific | ✅ | id, measurement_id, height, chest, ... |
| `maxi_measurements` | Maxi-specific | ✅ | id, measurement_id, full_height, ... |
| `orders` | Order management | ✅ | id, user_id, customer_id, status, dates |
| `payments` | Payment tracking | ✅ | id, user_id, customer_id, amount, mode |
| `settings` | User app settings | ✅ | user_id, dark_mode, primary_color |

### SQL Views

| View | Purpose | Used By |
|------|---------|---------|
| `v_order_summary` | Aggregated order stats | Dashboard |
| `v_payment_summary` | Total received/pending | Dashboard |
| `v_customer_report` | Customer-wise analytics | Dashboard |
| `v_date_payment_report` | Date-wise payments | Dashboard |
| `v_customer_delivery_summary` | Delivery tracking | Dashboard |

### RLS Policy Pattern

All tables have RLS policies enforcing user isolation:

```sql
CREATE POLICY "User [table] only"
ON [table]
FOR ALL
USING (user_id = auth.uid());
```

---

## 🧪 Testing

### Unit Test (Model)

```dart
test('Customer.fromJson should parse correctly', () {
  final json = {'id': 'uuid', 'name': 'John', 'phone': '1234567890'};
  final customer = Customer.fromJson(json);
  expect(customer.name, 'John');
});
```

### Service Test (Mock)

```dart
test('createCustomer should call Supabase correctly', () async {
  final mockClient = MockSupabaseClient();
  final service = SupabaseService(mockClient);
  
  when(mockClient.from('customers').insert(any))
      .thenAnswer((_) async => {'id': 'uuid', 'name': 'John'});
  
  final customer = Customer(name: 'John', phone: '1234567890');
  await service.createCustomer(customer);
  
  verify(mockClient.from('customers').insert(any)).called(1);
});
```

### Widget Test

```dart
testWidgets('LoginScreen should display login form', (tester) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(home: LoginScreen()),
    ),
  );
  
  expect(find.byType(TextFormField), findsNWidgets(2));
  expect(find.text('Sign In'), findsOneWidget);
});
```

---

## 🔧 Common Tasks

### Add New Feature Screen

1. Create screen file in `lib/ui/screens/[feature]/`
2. Create provider in `lib/core/providers/[feature]_providers.dart`
3. Add navigation from home screen
4. Test thoroughly

### Add New Model

1. Create model file in `lib/domain/models/[model].dart`
2. Use Freezed annotation
3. Run code generation
4. Create corresponding Supabase service methods
5. Create providers

```dart
// Example model
@freezed
class NewModel with _$NewModel {
  const factory NewModel({
    required String id,
    required String userId,
    required String field1,
  }) = _NewModel;

  factory NewModel.fromJson(Map<String, dynamic> json) 
      => _$NewModelFromJson(json);
}
```

### Apply Database Migration

1. Create migration file in `supabase/migrations/`
2. Test migration locally:
   ```bash
   # Via Supabase MCP
   execute_sql(query: "-- your migration SQL")
   ```
3. Apply to production:
   ```bash
   # Via Supabase MCP
   apply_migration(migration_file: "002_new_feature.sql")
   ```

### Update Freezed Model

1. Modify model class
2. Run code generation:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```
3. Update service methods if schema changed
4. Update UI if needed

### Debug Performance Issue

1. Use Dart MCP to analyze code:
   ```bash
   analyze_files()
   ```
2. Inspect widget tree:
   ```bash
   get_widget_tree()
   ```
3. Check database performance:
   ```bash
   # Via Supabase MCP
   get_advisors()
   execute_sql(query: "EXPLAIN ANALYZE SELECT ...")
   ```

---

## 🐛 Common Issues & Solutions

### Issue: Freezed code not generating

**Solution:**
```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: Supabase authentication not working

**Check:**
1. Correct credentials in `app_config.dart`
2. Network connectivity
3. Supabase project is active
4. Check Supabase logs via MCP: `get_logs(level: "error")`

### Issue: RLS policy blocking queries

**Debug:**
```bash
# Via Supabase MCP
execute_sql(query: "SELECT * FROM pg_policies WHERE tablename = 'customers'")

# Verify auth.uid() matches user_id
execute_sql(query: "SELECT auth.uid()")
```

### Issue: Provider not updating UI

**Check:**
1. Using `ref.watch()` not `ref.read()` in build method
2. Provider is returning updated data
3. State is immutable (use `copyWith()`)
4. `ref.invalidate()` called after mutations

### Issue: Hot reload not working

**Solution:**
```bash
# Via Dart MCP
hot_reload()

# Or restart app
flutter run
```

---

## 📝 Code Style Guidelines

### Naming Conventions

| Type | Convention | Example |
|------|-----------|---------|
| Files | snake_case | `customer_list_screen.dart` |
| Classes | PascalCase | `CustomerListScreen` |
| Variables | camelCase | `customerName` |
| Constants | camelCase or SCREAMING_SNAKE | `maxLength` or `MAX_LENGTH` |
| Providers | [name]Provider | `customersProvider` |
| Private | _prefix | `_privateMethod()` |

### File Organization

```dart
// 1. Imports (Flutter, packages, local)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/customer_providers.dart';

// 2. Provider definitions
final myProvider = Provider(...);

// 3. StatefulWidget/ConsumerWidget
class MyScreen extends ConsumerWidget {
  // 4. Constructor
  const MyScreen({super.key});

  // 5. Build method
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ...
  }
  
  // 6. Private methods
  void _privateMethod() {
    // ...
  }
}
```

### Error Handling

```dart
try {
  final result = await service.createCustomer(customer);
  // Success
} catch (e, stackTrace) {
  AppLogger.e('Failed to create customer', e, stackTrace);
  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ErrorMessages.handleAndLog(e))),
    );
  }
}
```

### Logging

```dart
AppLogger.i('🚀 Starting feature');  // Info
AppLogger.d('✅ Debug message');     // Debug
AppLogger.w('⚠️ Warning message');   // Warning
AppLogger.e('❌ Error message', e, stackTrace);  // Error
```

---

## 🔗 Useful Links

- [Flutter Documentation](https://docs.flutter.dev/)
- [Riverpod Documentation](https://riverpod.dev/)
- [Supabase Documentation](https://supabase.com/docs)
- [Freezed Package](https://pub.dev/packages/freezed)
- [Material Design 3](https://m3.material.io/)

---

## 🚀 MCP Quick Reference

### Dart MCP Commands

```bash
# Code analysis
analyze_files()

# Widget inspection
get_widget_tree()

# Hot reload
hot_reload()

# Run tests
run_tests(testPath: "test/...")

# Code formatting
dart_format()

# Symbol resolution
resolve_workspace_symbol("symbolName")

# Hover info
hover(symbol: "MyClass")
```

### Supabase MCP Commands

```bash
# Schema inspection
list_tables(schemas: ["public"])

# SQL execution
execute_sql(query: "SELECT * FROM customers")

# Migration management
list_migrations()
apply_migration(migration_file: "002_feature.sql")

# Performance
get_advisors()

# Monitoring
get_logs(level: "error")
```

---

## 📞 Need Help?

1. Check `ARCHITECTURE.md` for detailed architecture docs
2. Check `PROJECT_ANALYSIS.md` for comprehensive analysis
3. Check `ARCHITECTURE_FLOW.md` for visual diagrams
4. Use Dart MCP `analyze_files()` for code issues
5. Use Supabase MCP `get_advisors()` for DB issues

---

**Last Updated:** Sunday, January 18, 2026  
**Maintained By:** Cursor AI
