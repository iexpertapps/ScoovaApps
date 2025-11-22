# Scoova Platform

A comprehensive review platform for international schools, enabling staff, parents, and alumni to review and explore international schools worldwide. All reviews are completely anonymous with no ability to be tracked back to individuals.

## Overview

Scoova is a multi-platform application consisting of:
- **Mobile App**: Flutter-based iOS and Android application
- **Backend API**: Django REST Framework backend
- **Web Platform**: (Future implementation)

## Key Features

- 🔒 **Anonymous Reviews**: Completely anonymous review system with no user tracking
- 🏫 **School Profiles**: Comprehensive school profiles with programs, facilities, and staff information
- 👥 **People Reviews**: Review management staff and educators
- 📊 **Surveys**: School-initiated pulse surveys
- 💳 **Subscriptions**: Subscription-based access model
- 🌍 **Location-Based Search**: Find schools by location with distance calculations
- ✅ **Moderation**: All reviews require moderation before publishing

## Project Structure

```
ScoovaApps/
├── mobile/              # Flutter mobile application
├── backend/             # Django REST Framework API
├── docs/                # Project documentation
├── srs.md               # Software Requirements Specification
├── feature-specification.md  # Detailed feature specifications
├── API_COLLECTION.md    # API documentation
└── architecture.md      # System architecture
```

## Quick Start

### Mobile App

```bash
cd mobile
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

See [mobile/README.md](./mobile/README.md) for detailed setup instructions.

### Backend API

```bash
cd backend
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver
```

## Documentation

- **[SRS](./srs.md)**: Software Requirements Specification
- **[Feature Specification](./feature-specification.md)**: Detailed acceptance criteria
- **[API Documentation](./API_COLLECTION.md)**: Complete API specifications
- **[Architecture](./architecture.md)**: System architecture overview
- **[Backend Guide](./backend.md)**: Backend architecture and implementation
- **[Frontend Guide](./frontend.md)**: Frontend design system and components
- **[Production Readiness](./PRODUCTION_READINESS_VERIFICATION.md)**: Production readiness verification

## Architecture

### Mobile App
- **Pattern**: Clean Architecture + MVVM + BLoC
- **State Management**: BLoC (flutter_bloc)
- **Dependency Injection**: GetIt
- **Networking**: Retrofit + Dio
- **Local Storage**: FlutterSecureStorage + Hive

### Backend
- **Framework**: Django REST Framework
- **Database**: PostgreSQL (production), SQLite (development)
- **Authentication**: JWT tokens
- **Deployment**: UK-based servers (GDPR compliance)

## Key Principles

1. **Anonymous Reviews**: Reviews are completely anonymous, cannot be tracked to users
2. **Moderation Required**: All reviews must be moderated before publishing
3. **No Edit/Delete**: Users cannot edit/delete their reviews after submission
4. **Subscription-Based**: Full access requires subscription
5. **GDPR Compliance**: All data stored in UK

## Development

See [CONTRIBUTING.md](./CONTRIBUTING.md) for contribution guidelines.

### Coding Standards
- Flutter/Dart: Follow Dart Style Guide and `analysis_options.yaml`
- Python/Django: Follow PEP 8 and Django best practices
- See `.editorconfig` for editor configuration

### Testing
- Unit tests for business logic
- Widget tests for UI components
- Integration tests for critical flows
- Target: >70% test coverage

## Environment Setup

### Mobile App
1. Copy `.env.example` to `.env` in the `mobile/` directory
2. Configure environment variables (API URLs, Firebase, Stripe, OAuth)
3. See [mobile/ENV_SETUP.md](./mobile/ENV_SETUP.md) for details

### Backend
1. Configure database settings
2. Set up environment variables
3. Run migrations

## License

See [LICENSE](./LICENSE) for details.

## Status

**Current Version**: 1.0.0

See [PRODUCTION_READINESS_VERIFICATION.md](./PRODUCTION_READINESS_VERIFICATION.md) for current production readiness status.

---

**Scoova** - Reviewing International Schools Worldwide 🌍

