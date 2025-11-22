# Scoova Project Context

## Project Overview
Scoova is a comprehensive online platform for staff, parents, and alumni to review and explore international schools worldwide, and the management staff they employ.

## Key Documents
- **SRS**: `srs.md` - Software Requirements Specification (Source of Truth)
- **Feature Spec**: `feature-specification.md` - Detailed feature specifications with acceptance criteria
- **API Docs**: `API_COLLECTION.md` - Complete API endpoint documentation
- **Alignment**: `ALIGNMENT_ANALYSIS.md` - SRS vs Feature Spec vs API alignment
- **Architecture**: `architecture.md` - System architecture overview
- **Backend**: `backend.md` - Backend architecture and implementation guide
- **Frontend**: `frontend.md` - Frontend design system and component architecture

## Core Principles
1. **Anonymous Reviews**: All reviews are completely anonymous with no ability to be tracked back to individuals
2. **Moderation Required**: All reviews must be moderated by admins before publishing (SLA = 2 days)
3. **Subscription-Based**: Full access requires subscription (monthly/yearly)
4. **No Edit/Delete**: Reviews cannot be edited or deleted by users after posting
5. **GDPR Compliance**: All data must be kept in the UK, comply with GDPR

## Technology Stack
- **Backend**: Django REST Framework (inferred from API structure)
- **Mobile**: Flutter (iOS/Android)
- **Payment**: Stripe (Card/Google Pay/Apple Pay)
- **Authentication**: Email/Password, Google OAuth, Apple Sign-In
- **Notifications**: Push notifications (FCM/APNS)
- **Database**: PostgreSQL with PostGIS (UK region)
- **Cache**: Redis (UK region)

## User Roles
1. **Anonymous Reviewer**: Can submit reviews without login
2. **Free User**: Can submit reviews, see highlights only
3. **Subscriber**: Full access to all reviews and features
4. **School Admin**: Manage school profile, reply to reviews, create surveys
5. **Platform Admin**: Moderate content, manage subscriptions, verify claims

## Common Patterns
- **Anonymous Reviews**: No auth required, rate limited (5/hour per device/IP)
- **People Reviews**: Only one form type (validate to prevent long form)
- **School Subscriptions**: Separate "Institution" tier
- **Review Moderation**: All reviews start as "pending" status
- **Location Search**: Requires lat/long, returns distance_km

## Important Reminders
- Reviews cannot be edited/deleted by users after submission
- People reviews cannot use long form (validation required)
- All reviews require moderation before publishing
- School profile changes need admin approval
- Surveys can auto-create school profiles
- All data must be stored in UK (GDPR compliance)

