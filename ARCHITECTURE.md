# Architecture Documentation - StitchUp

## Overview

StitchUp is built using **Clean Architecture** principles with clear separation of concerns across three layers: **Data**, **Domain**, and **UI**.

## Architecture Layers

### 1. Domain Layer (`lib/domain/`)

**Purpose**: Contains business logic and entities, independent of external frameworks.

#### Models (`lib/domain/models/`)
- Pure data classes using Freezed
- Immutable and type-safe
- JSON serialization support
- Enum types with extensions for database mapping

**Models:**
- `Profile` - User profile information
- `Customer` - Customer entity
- `Measurement` - Base measurement record
- `ChudiMeasurement`, `BlouseMeasurement`, `MaxiMeasurement` - Type-specific measurements
- `Order` - Order entity with status enum
- `Payment` - Payment entity with mode enum
- `AppSettings` - User settings
- `MeasurementField` - Form field configuration

#### Configuration (`lib/domain/config/`)
- `MeasurementConfig` - Dynamic form field definitions
- Config-driven approach (not hardcoded forms)

### 2. Data Layer (`lib/data/`)

**Purpose**: Handles all external data sources (Supabase, APIs, local storage).

#### Services (`lib/data/services/`)
- `SupabaseService` - Single source of truth for all Supabase operations
- RLS-aware queries (automatically filtered by `auth.uid()`)
- Type-safe data access
- Error handling

**Key Methods:**
- CRUD operations for all entities
- Report queries using SQL views
- Authentication methods
- Settings persistence

### 3. UI Layer (`lib/ui/`)

**Purpose**: Presentation layer using Flutter widgets.

#### Screens (`lib/ui/screens/`)
- **Auth**: Login/Sign Up
- **Home**: Bottom navigation with Dashboard, Customers, Orders, Settings
- **Customers**: List, Details, Form (bottom sheet)
- **Measurements**: Dynamic form builder
- **Orders**: List and creation
- **Reports**: Dashboard with SQL view data
- **Settings**: Theme and app configuration

#### Widgets (`lib/ui/widgets/`)
- `MeasurementFormBuilder` - Dynamic form generation from config
- Reusable UI components

### 4. Core Layer (`lib/core/`)

**Purpose**: Cross-cutting concerns and app-wide configuration.

#### Providers (`lib/core/providers/`)
- **Riverpod** state management
- `supabase_provider` - Supabase client
- `authStateProvider` - Authentication state stream
- `customer_providers` - Customer state management
- `order_providers` - Order state management
- `payment_providers` - Payment state management
- `settings_providers` - Settings state management
- `report_providers` - Report data providers

#### Theme (`lib/core/theme/`)
- Material 3 theme configuration
- Light/Dark mode support
- Dynamic primary color
- Consistent design system

#### Config (`lib/core/config/`)
- App configuration (Supabase credentials)
- Environment-specific settings

## State Management

### Riverpod Pattern

1. **Providers**: Define data sources and state
2. **StateNotifiers**: Manage complex state with business logic
3. **FutureProviders**: Async data fetching
4. **StreamProviders**: Real-time data streams

### Example Flow

```
UI Widget → Riverpod Provider → SupabaseService → Supabase → Database
                ↓
         State Update
                ↓
         UI Rebuild
```

## Multi-Tenancy Implementation

### Database Level (RLS)

Every table has:
```sql
ALTER TABLE table_name ENABLE ROW LEVEL SECURITY;

CREATE POLICY "User data only"
ON table_name
FOR ALL
USING (user_id = auth.uid());
```

### Application Level

- All queries automatically filtered by `auth.uid()`
- No manual user_id filtering needed in app code
- Supabase handles isolation automatically

## Data Flow

### Creating a Customer

1. User fills form in `CustomerFormSheet`
2. Form calls `customerListNotifierProvider.createCustomer()`
3. Notifier calls `SupabaseService.createCustomer()`
4. Service inserts with `user_id = auth.uid()`
5. RLS policy ensures only current user can see it
6. Provider updates state
7. UI rebuilds with new customer

### Reading Data

1. UI watches `customersProvider`
2. Provider calls `SupabaseService.getCustomers()`
3. Service queries with RLS automatically filtering
4. Returns only current user's data
5. UI displays results

## Security

### Row Level Security (RLS)

- **Enforced at database level**
- **Cannot be bypassed by application code**
- **Automatic filtering** on all queries
- **User isolation** guaranteed

### Authentication

- Supabase Auth handles all auth operations
- JWT tokens managed automatically
- Session persistence
- Secure password hashing

## Performance Optimizations

### Database

1. **Indexes**: On all foreign keys and frequently queried columns
2. **SQL Views**: Pre-computed aggregations for reports
3. **RLS**: Efficient filtering at database level

### Application

1. **Riverpod**: Automatic caching and invalidation
2. **Freezed**: Immutable models for efficient comparisons
3. **Lazy Loading**: Data loaded on demand
4. **Pagination**: Can be added for large datasets

## Testing Strategy

### Unit Tests
- Domain models
- Business logic in providers
- Service layer methods

### Integration Tests
- Supabase service integration
- End-to-end user flows

### Widget Tests
- UI components
- Form validation
- User interactions

## Future Enhancements

1. **Offline Support**: Local caching with sync
2. **Real-time Updates**: Supabase Realtime subscriptions
3. **File Storage**: Measurement photos/images
4. **Export**: PDF reports, Excel exports
5. **Notifications**: Order reminders, payment alerts
6. **Analytics**: Advanced reporting and charts

## Best Practices Followed

1. ✅ **Separation of Concerns**: Clear layer boundaries
2. ✅ **Dependency Injection**: Riverpod providers
3. ✅ **Immutable State**: Freezed models
4. ✅ **Type Safety**: Strong typing throughout
5. ✅ **Error Handling**: Try-catch with user feedback
6. ✅ **Code Generation**: Freezed for boilerplate reduction
7. ✅ **Security First**: RLS at database level
8. ✅ **Scalability**: Architecture supports growth

## Code Generation

The app uses **Freezed** for:
- Immutable data classes
- JSON serialization
- Copy methods
- Equality and hashCode

**Run after model changes:**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Dependencies

### Core
- `flutter_riverpod` - State management
- `supabase_flutter` - Backend as a service
- `freezed` - Code generation
- `json_annotation` - JSON serialization

### UI
- `flutter_slidable` - Swipe actions
- `intl` - Date formatting
- `go_router` - Navigation (can be added)

### Utilities
- `uuid` - ID generation

## Folder Structure

```
lib/
├── core/
│   ├── config/
│   ├── providers/
│   └── theme/
├── data/
│   └── services/
├── domain/
│   ├── config/
│   └── models/
└── ui/
    ├── screens/
    └── widgets/
```

This structure ensures:
- Easy navigation
- Clear responsibilities
- Scalable organization
- Team collaboration

