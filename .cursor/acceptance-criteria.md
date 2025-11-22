# Acceptance Criteria Reference

**Quick Reference**: See `feature-specification.md` for complete acceptance criteria with detailed scenarios.

## Common Patterns (Quick Reference)
- **Anonymous Reviews**: No auth required, rate limited (5/hour per device/IP)
- **People Reviews**: Only one form type (validate to prevent long form)
- **Review Moderation**: All reviews start as "pending" status
- **Location Search**: Requires lat/long, returns distance_km
- **School Subscriptions**: Separate "Institution" tier

## Review Features

### AC-REV-001: Anonymous Review Submission
- User can submit without creating account
- No user account linked to review
- Review marked as "pending moderation"
- User receives confirmation message

### AC-REV-003: Review Type Selection
- Schools: Short Form and Long Form options
- People: Only one form type (validate to prevent long form)
- Selection required before proceeding

### AC-REV-009: Review Edit/Delete Restrictions
- Users cannot edit their reviews
- Users cannot delete their reviews
- Only platform admins can edit/delete
- Anonymous reviews cannot be tracked

### AC-REV-010: Review Reassignment
- Platform admin can reassign to correct school/person
- Reassignment logged for audit
- Review counts updated

### AC-REV-011: Review Merge
- Platform admin can merge duplicate reviews
- Merge action logged
- Merged reviews marked (not deleted)

## Subscription Features

### AC-SUB-001: Subscription Plan Display
- Show Monthly and Yearly options
- Clear pricing display
- Benefits listed for each plan

### AC-SUB-002: Stripe Payment Integration
- Payment methods: Card/Google Pay/Apple Pay
- Secure payment processing
- Immediate activation upon success

## School Admin Features

### AC-SCHOOL-003: School Profile Management
- Can edit: name, contact, programs, facilities
- Changes require admin approval
- Pending changes marked as "pending approval"

### AC-SCHOOL-006: Reply to Reviews
- Can compose reply (one per review)
- Reply submitted for moderation
- Cannot edit reply after submission

### AC-SCHOOL-007: Create Custom Survey
- Add dynamic fields (text, rating, checkbox)
- Set survey title and description
- Save as draft until published

### AC-SCHOOL-008: Upload CSV for Surveys
- CSV parsed and validated
- Unique survey links generated
- Invitation emails sent automatically

## Platform Admin Features

### AC-ADMIN-001: Review Moderation
- Can approve, reject, or remove reviews
- Can reassign/merge reviews
- Actions logged for audit

### AC-ADMIN-005: Platform Admin Notifications
- Notifications for new reviews (moderation)
- Notifications for new subscriptions
- Notifications for school claim requests
- Configurable preferences

## Browse Features

### AC-BROWSE-001: Separate Sections
- Two distinct sections: Schools and People
- Switch between sections via tabs
- Independent search/filter

### AC-BROWSE-004: "Closest to Me" Filter
- Request location permission if needed
- Determine current location
- Sort by distance (nearest first)
- Display distance for each result

## Important Validation Rules
- **People Reviews**: Cannot use long form (must validate and reject)
- **Anonymous Reviews**: Rate limited to 5/hour per device/IP
- **Review Status**: All new reviews start as "pending"
- **School Auto-Create**: If school_name provided and school_id missing, auto-create blank profile
- **Edit/Delete**: Users cannot edit/delete reviews (only platform admins)
- **Moderation**: All reviews must be moderated before publishing (SLA: 2 days)

