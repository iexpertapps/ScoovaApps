# Coding Standards

## Code Style
- Follow language-specific style guides (PEP 8 for Python, Dart/Flutter style guide)
- Use meaningful variable and function names
- Add comments for complex logic
- Keep functions focused and single-purpose

## API Development
- All endpoints must match `API_COLLECTION.md` specifications
- Use consistent response formats:
  ```json
  {
    "success": true,
    "message": "Description",
    "data": {...}
  }
  ```
- Include proper error handling with appropriate HTTP status codes
- Implement rate limiting where specified
- Add authentication/authorization checks as per API docs

## Review System Rules
- **Anonymous Reviews**: Must not require authentication
- **No User Tracking**: Reviews cannot be linked to user accounts
- **Validation**: People reviews only accept one form type (not long form)
- **Moderation**: All reviews start as "pending" status
- **Edit/Delete**: Only platform admins can edit/delete reviews

## Subscription System
- Support monthly and yearly billing cycles
- Integrate Stripe for payments (Card/Google Pay/Apple Pay)
- Separate tiers: Individual (users) and Institution (schools)
- Handle webhook events for subscription status updates

## Security Requirements
- All data stored in UK (GDPR compliance)
- Encrypt sensitive data
- Validate all user inputs
- Implement proper authentication/authorization
- Rate limiting for anonymous endpoints

## Testing Requirements
- Write unit tests for business logic
- Integration tests for API endpoints
- Test anonymous review submission
- Test subscription workflows
- Test moderation flows

