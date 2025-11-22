# Feature Implementation Guidelines

## Review Features

### Anonymous Review Submission
- Endpoint: `POST /reviews/anonymous/`
- No authentication required
- Rate limiting: 5 reviews per hour per device/IP
- Auto-creates school profile if school_name provided and school_id doesn't exist
- Returns `unlock_eligible: true` for free users

### Review Types
- **Schools**: Support both "short" and "long" form types
- **People**: Only support one form type (validate to prevent long form)
- Review questions are standardized via question sets

### Review Moderation
- All reviews start with `status: "pending"`
- Platform admins can approve/reject/remove
- SLA: 2 days (not strict)
- Reviews not visible until approved

### Review Restrictions
- Users CANNOT edit their reviews after submission
- Users CANNOT delete their reviews after submission
- Only platform admins can edit/delete
- Anonymous reviews cannot be tracked by users

## Subscription Features

### Subscription Tiers
- **Free**: Limited access, review highlights only
- **Premium (Individual)**: Full access for users
- **Institution**: Full access for schools

### Payment Integration
- Stripe integration required
- Support: Credit/Debit Card, Google Pay, Apple Pay
- Monthly and yearly billing cycles
- Webhook handling for subscription events

## School Admin Features

### Profile Management
- Can edit: name, contact details, programs, facilities
- Changes require platform admin approval before publishing
- Can upload images (static profile layout)
- Can add management staff (People)

### Review Replies
- Can reply once per review
- Replies subject to moderation
- Cannot edit reply after submission

### Surveys
- Can create custom surveys with dynamic fields
- Can upload CSV of email addresses
- System generates unique survey links
- Recipients can complete via web/mobile
- Survey respondents can optionally join Scoova

## Platform Admin Features

### Moderation
- Approve/reject/remove reviews
- Reassign reviews to correct school/person
- Merge duplicate reviews
- All actions logged for audit

### Notifications
- Receive notifications for:
  - New reviews requiring moderation
  - New subscriptions (user/school)
  - School claim requests
- Configurable notification preferences

## Browse & Search

### Separate Sections
- Schools and People are separate sections
- Independent search/filter for each section

### Filters
- Location (country/city)
- "Closest to Me" (requires lat/long)
- Name search
- Results sorted by distance when location provided

