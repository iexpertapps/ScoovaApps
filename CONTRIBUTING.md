# Contributing to Scoova

Thank you for your interest in contributing to Scoova! This document provides guidelines and instructions for contributing to the project.

## Code of Conduct

- Be respectful and inclusive
- Welcome newcomers and help them learn
- Focus on constructive feedback
- Respect different viewpoints and experiences

## Getting Started

1. Fork the repository
2. Clone your fork: `git clone <your-fork-url>`
3. Create a branch: `git checkout -b feature/your-feature-name`
4. Make your changes
5. Commit your changes: `git commit -m "Add: description of changes"`
6. Push to your fork: `git push origin feature/your-feature-name`
7. Create a Pull Request

## Development Setup

### Mobile App (Flutter)

1. Navigate to the mobile directory: `cd mobile`
2. Install dependencies: `flutter pub get`
3. Generate code: `flutter pub run build_runner build --delete-conflicting-outputs`
4. Run the app: `flutter run`

See [mobile/README.md](./mobile/README.md) for detailed setup instructions.

### Backend (Django)

1. Navigate to the backend directory: `cd backend`
2. Create a virtual environment: `python -m venv venv`
3. Activate the virtual environment:
   - macOS/Linux: `source venv/bin/activate`
   - Windows: `venv\Scripts\activate`
4. Install dependencies: `pip install -r requirements.txt`
5. Run migrations: `python manage.py migrate`
6. Run the server: `python manage.py runserver`

## .cursorrules Compliance

**IMPORTANT:** All code must comply with `.cursorrules` requirements. This is mandatory for all contributions.

### Key Principles (Must Follow)
1. **Anonymous Reviews**: Reviews are completely anonymous, cannot be tracked to users
2. **Moderation Required**: All reviews must be moderated before publishing
3. **No Edit/Delete**: Users cannot edit/delete their reviews after submission
4. **Subscription-Based**: Full access requires subscription
5. **GDPR Compliance**: All data stored in UK

### Before Submitting PR
- [ ] Review `.cursorrules` file
- [ ] Use `.cursor/CODE_REVIEW_CHECKLIST.md` to verify compliance
- [ ] Ensure all key principles are followed
- [ ] Verify common patterns are implemented correctly
- [ ] Check backend/mobile-specific patterns if applicable

### Code Review Checklist
See [`.cursor/CODE_REVIEW_CHECKLIST.md`](.cursor/CODE_REVIEW_CHECKLIST.md) for comprehensive compliance checklist.

**Common Issues to Avoid:**
- ❌ Adding user-facing edit/delete review endpoints
- ❌ Allowing people reviews to use long form
- ❌ Creating reviews without `status='pending'`
- ❌ Missing rate limiting on anonymous endpoints
- ❌ Not validating location search coordinates

## Coding Standards

### Flutter/Dart

- Follow the [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use `analysis_options.yaml` for linting rules
- Run `flutter analyze` before committing
- Write unit tests for new features
- Follow Clean Architecture + MVVM + BLoC patterns
- **Reference `.cursorrules` for mobile-specific patterns**

### Python/Django

- Follow [PEP 8](https://www.python.org/dev/peps/pep-0008/)
- Use type hints where possible
- Write docstrings for functions and classes
- Follow Django best practices
- **Reference `.cursorrules` for backend-specific patterns**

## Commit Messages

Use clear, descriptive commit messages:

- **Add:** for new features
- **Fix:** for bug fixes
- **Update:** for updates to existing features
- **Refactor:** for code refactoring
- **Docs:** for documentation changes
- **Test:** for test additions or changes

Example:
```
Add: anonymous review submission with rate limiting
Fix: school search distance calculation
Update: subscription flow error handling
```

## Pull Request Process

1. Ensure your code follows the project's coding standards
2. **Verify `.cursorrules` compliance using the checklist**
3. Write or update tests as needed
4. Update documentation if necessary
5. Ensure all tests pass
6. Request review from maintainers
7. Address any feedback

**PR Checklist:**
- [ ] Code follows `.cursorrules` requirements
- [ ] All tests pass
- [ ] Documentation updated (if needed)
- [ ] Code review checklist completed

## Testing

- Write tests for new features
- Ensure all existing tests pass
- Aim for >70% test coverage
- Include integration tests for critical flows

## Documentation

- Update relevant documentation when adding features
- Add comments for complex logic
- Update API documentation if endpoints change
- Keep README files up to date

## Questions?

If you have questions, please:
- Check existing documentation
- Search existing issues
- Create a new issue with the "question" label

Thank you for contributing to Scoova! 🎉

