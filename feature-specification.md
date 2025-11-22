# Scoova Mobile App - Feature Specification

**Generated from SRS v1.0**  
**Date:** 2025-01-XX

---

## Table of Contents
1. [Feature Matrix](#1-feature-matrix)
2. [Acceptance Criteria](#2-acceptance-criteria)
3. [User Journeys](#3-user-journeys)
4. [Screen Map](#4-screen-map)

---

## 1. Feature Matrix

### 1.1 Feature Matrix by User Role

| Feature | Anonymous Reviewer | Free User | Subscriber | School Admin | Platform Admin |
|---------|-------------------|-----------|------------|--------------|----------------|
| **Authentication** |
| Email/Password Login | ❌ | ❌ | ✅ | ✅ | ✅ |
| Google Sign-In | ❌ | ❌ | ✅ | ✅ | ✅ |
| Apple Sign-In | ❌ | ❌ | ✅ | ✅ | ✅ |
| **Reviews** |
| Submit Anonymous Review | ✅ | ✅ | ✅ | ❌ | ❌ |
| View Review Highlights | ✅ | ✅ | ❌ | ✅ | ✅ |
| View Full Reviews | ❌ | ❌ | ✅ | ✅ | ✅ |
| Select Reviewer Type (Alumni/Educator/Parent) | ✅ | ✅ | ✅ | ❌ | ❌ |
| Choose Review Type (Short/Long) | ✅ | ✅ | ✅ | ❌ | ❌ |
| Auto-create School Profile | ✅ | ✅ | ✅ | ❌ | ❌ |
| Unlock One Review (after posting) | ❌ | ✅ | ❌ | ❌ | ❌ |
| **School & People** |
| Browse Schools | ❌ | ❌ | ✅ | ✅ | ✅ |
| Browse People | ❌ | ❌ | ✅ | ✅ | ✅ |
| Search Schools/People | ❌ | ❌ | ✅ | ✅ | ✅ |
| Filter by Location | ❌ | ❌ | ✅ | ✅ | ✅ |
| Filter "Closest to Me" | ❌ | ❌ | ✅ | ✅ | ✅ |
| Filter by Name | ❌ | ❌ | ✅ | ✅ | ✅ |
| View School Profile | ✅ (Limited) | ✅ (Limited) | ✅ (Full) | ✅ (Full) | ✅ (Full) |
| View People Profile | ✅ (Limited) | ✅ (Limited) | ✅ (Full) | ✅ (Full) | ✅ (Full) |
| Follow School/People | ❌ | ❌ | ✅ | ✅ | ✅ |
| **Subscriptions** |
| View Subscription Plans | ✅ | ✅ | ✅ | ✅ | ❌ |
| Purchase Monthly Subscription | ❌ | ✅ | ✅ | ✅ | ❌ |
| Purchase Yearly Subscription | ❌ | ✅ | ✅ | ✅ | ❌ |
| Pay via Stripe (Card/Google Pay/Apple Pay) | ❌ | ✅ | ✅ | ✅ | ❌ |
| **School Admin Features** |
| Claim School Page | ❌ | ❌ | ❌ | ✅ | ❌ |
| Verify School Email | ❌ | ❌ | ❌ | ✅ | ❌ |
| Manage School Profile | ❌ | ❌ | ❌ | ✅ | ❌ |
| Upload School Images | ❌ | ❌ | ❌ | ✅ | ❌ |
| Add Management Staff (People) | ❌ | ❌ | ❌ | ✅ | ❌ |
| Reply to Reviews | ❌ | ❌ | ❌ | ✅ | ✅ |
| Create Custom Surveys | ❌ | ❌ | ❌ | ✅ | ❌ |
| Upload CSV for Survey Distribution | ❌ | ❌ | ❌ | ✅ | ❌ |
| View School Analytics | ❌ | ❌ | ❌ | ✅ | ❌ |
| **Platform Admin Features** |
| Moderate Reviews | ❌ | ❌ | ❌ | ❌ | ✅ |
| Approve/Reject Reviews | ❌ | ❌ | ❌ | ❌ | ✅ |
| Remove Reviews | ❌ | ❌ | ❌ | ❌ | ✅ |
| Manage Subscriptions | ❌ | ❌ | ❌ | ❌ | ✅ |
| Verify School Claims | ❌ | ❌ | ❌ | ❌ | ✅ |
| Reply to Any Review | ❌ | ❌ | ❌ | ❌ | ✅ |
| Create/Update School Pages | ❌ | ❌ | ❌ | ❌ | ✅ |
| Create/Update People Pages | ❌ | ❌ | ❌ | ❌ | ✅ |
| Generate Reports | ❌ | ❌ | ❌ | ❌ | ✅ |
| **Notifications** |
| Receive Push Notifications | ❌ | ❌ | ✅ | ✅ | ✅ |
| Configure Notification Preferences | ❌ | ❌ | ✅ | ✅ | ✅ |
| **Surveys** |
| Complete Survey (via link) | ✅ | ✅ | ✅ | ❌ | ❌ |
| Join Scoova after Survey | ✅ | ✅ | ✅ | ❌ | ❌ |

### 1.2 Feature Priority Matrix

| Feature Category | Priority | MVP | Post-MVP |
|-----------------|----------|-----|----------|
| Anonymous Review Submission | P0 | ✅ | |
| Subscription System | P0 | ✅ | |
| School/People Browsing | P0 | ✅ | |
| Search & Filter | P0 | ✅ | |
| Authentication (Email/Google/Apple) | P0 | ✅ | |
| Push Notifications | P0 | ✅ | |
| School Admin Profile Management | P0 | ✅ | |
| Review Moderation (Admin) | P0 | ✅ | |
| Claim Page Workflow | P1 | ✅ | |
| Survey System | P1 | ✅ | |
| Analytics Dashboard | P1 | ✅ | |
| AI Review Summary | P2 | | ✅ |
| AI Language Support | P2 | | ✅ |
| Compare Schools | P2 | | ✅ |

---

## 2. Acceptance Criteria

### 2.1 Authentication Features

#### AC-AUTH-001: Email/Password Login
- **Given** a user is on the login screen
- **When** they enter valid email and password
- **Then** they are authenticated and redirected to the home screen
- **And** their session is maintained across app restarts
- **And** invalid credentials show appropriate error message

#### AC-AUTH-002: Google Sign-In
- **Given** a user is on the login screen
- **When** they tap "Sign in with Google"
- **Then** Google authentication flow is initiated
- **And** upon successful authentication, user is logged in
- **And** user profile is created/updated with Google account info

#### AC-AUTH-003: Apple Sign-In
- **Given** a user is on the login screen (iOS only)
- **When** they tap "Sign in with Apple"
- **Then** Apple authentication flow is initiated
- **And** upon successful authentication, user is logged in
- **And** user profile is created/updated with Apple account info

### 2.2 Review Features

#### AC-REV-001: Anonymous Review Submission
- **Given** a user (logged in or not) wants to submit a review
- **When** they navigate to review submission
- **Then** they can submit without creating an account
- **And** no user account is linked to the review
- **And** review is marked as "pending moderation"
- **And** user receives confirmation message

#### AC-REV-002: Reviewer Type Selection
- **Given** a user is submitting a review
- **When** they reach the reviewer type step
- **Then** they see a dropdown with options: Alumni, Educator, Parent
- **And** selection is required before proceeding
- **And** selected type is saved with the review

#### AC-REV-003: Review Type Selection (Short/Long)
- **Given** a user is submitting a school review
- **When** they reach the review type selection
- **Then** they see options: Short Form, Long Form
- **And** each type shows different question sets
- **And** selection is required before proceeding
- **And** People reviews have only one form type
- **And** system prevents selection of long form for people reviews
- **And** validation error is shown if long form is attempted for people

#### AC-REV-004: Review Content Display (Non-Subscribers)
- **Given** a non-subscriber views a school/people profile
- **When** they scroll to reviews section
- **Then** they see review highlights (blurred/preview text)
- **And** a CTA button "Subscribe to Unlock Full Reviews" is visible
- **And** tapping CTA navigates to subscription screen

#### AC-REV-005: Review Content Display (Subscribers)
- **Given** a subscriber views a school/people profile
- **When** they scroll to reviews section
- **Then** they see all reviews in full (unblurred)
- **And** reviews show reviewer type badge
- **And** reviews show weighted scores by category

#### AC-REV-006: Auto-Create School Profile
- **Given** a reviewer enters a school name not in the system
- **When** they submit the review
- **Then** a blank school profile is auto-created with the name
- **And** platform admin receives notification
- **And** review is linked to the new school profile

#### AC-REV-007: Unlock One Review (Free User)
- **Given** a free user submits a review
- **When** they complete the review submission
- **Then** they see option to "Unlock One Full Review"
- **And** they can select any review to unlock
- **And** unlocked review remains accessible for 24 hours

#### AC-REV-008: Review Moderation Status
- **Given** a review is submitted
- **When** it's pending moderation
- **Then** it's not visible to any users
- **And** platform admin sees it in moderation queue
- **And** after approval (within 2-day SLA), it becomes visible

#### AC-REV-009: Review Edit/Delete Restrictions
- **Given** a user has submitted a review (anonymous or authenticated)
- **When** they attempt to edit or delete their review
- **Then** edit functionality is not available
- **And** delete functionality is not available
- **And** only platform admins can edit/delete reviews
- **And** users cannot track their anonymous reviews after submission

#### AC-REV-010: Review Reassignment
- **Given** a platform admin identifies a review assigned to wrong school/person
- **When** they use reassignment feature
- **Then** they can select the correct school/person
- **And** review is moved to correct entity
- **And** reassignment is logged for audit
- **And** original entity's review count is updated

#### AC-REV-011: Review Merge
- **Given** a platform admin identifies duplicate reviews
- **When** they use merge feature
- **Then** they can select source reviews to merge
- **And** they can select target review to merge into
- **And** duplicate reviews are merged into target
- **And** merge action is logged for audit
- **And** merged reviews are marked as merged (not deleted)

### 2.3 Subscription Features

#### AC-SUB-001: Subscription Plan Display
- **Given** a user navigates to subscription screen
- **When** they view available plans
- **Then** they see Monthly and Yearly options
- **And** pricing is clearly displayed
- **And** benefits of each plan are listed

#### AC-SUB-002: Stripe Payment Integration
- **Given** a user selects a subscription plan
- **When** they proceed to payment
- **Then** Stripe payment sheet is displayed
- **And** payment methods available: Credit/Debit Card, Google Pay, Apple Pay
- **And** payment is processed securely
- **And** upon success, subscription is activated

#### AC-SUB-003: Subscription Activation
- **Given** a user completes payment
- **When** payment is successful
- **Then** subscription is immediately activated
- **And** user gains access to full reviews
- **And** subscription status is visible in profile
- **And** renewal date is displayed

### 2.4 Browse & Search Features

#### AC-BROWSE-001: Separate Sections (Schools/People)
- **Given** a subscriber navigates to browse
- **When** they view the main browse screen
- **Then** they see two distinct sections: "Schools" and "People"
- **And** they can switch between sections via tabs
- **And** each section has independent search/filter

#### AC-BROWSE-002: Search Functionality
- **Given** a subscriber is in Schools or People section
- **When** they use the search bar
- **Then** results update in real-time as they type
- **And** results are filtered by name matching
- **And** search is case-insensitive

#### AC-BROWSE-003: Location Filter
- **Given** a subscriber is browsing schools/people
- **When** they apply location filter
- **Then** they can select country/city from dropdown
- **And** results are filtered to selected location
- **And** filter persists until cleared

#### AC-BROWSE-004: "Closest to Me" Filter
- **Given** a subscriber is browsing schools/people
- **When** they tap "Closest to Me"
- **Then** app requests location permission (if not granted)
- **And** current location is determined
- **And** results are sorted by distance (nearest first)
- **And** distance is displayed for each result

#### AC-BROWSE-005: Follow Feature
- **Given** a subscriber views a school/people profile
- **When** they tap "Follow" button
- **Then** item is added to their following list
- **And** they receive push notifications for updates
- **And** button changes to "Following" state

### 2.5 School Admin Features

#### AC-SCHOOL-001: Claim School Page
- **Given** a school profile exists without an admin
- **When** a user taps "Claim This Page"
- **Then** they are prompted to enter school email
- **And** email must be verified (school/business domain)
- **And** claim request is submitted to platform admin
- **And** user receives confirmation message

#### AC-SCHOOL-002: Email Verification
- **Given** a user submits claim request
- **When** they enter email address
- **Then** system validates email format
- **And** certain patterns (e.g., admin@school.com) auto-verify
- **And** others require manual platform admin approval
- **And** verification email is sent

#### AC-SCHOOL-003: School Profile Management
- **Given** a verified school admin is logged in
- **When** they navigate to their school profile
- **Then** they can edit: name, contact details, programs, facilities
- **And** changes require admin approval before publishing
- **And** pending changes are marked as "pending approval"

#### AC-SCHOOL-004: Image Upload
- **Given** a school admin is editing profile
- **When** they upload images
- **Then** they can select from device gallery or camera
- **And** images are uploaded to server
- **And** upload progress is shown
- **And** uploaded images appear in profile gallery

#### AC-SCHOOL-005: Add Management Staff
- **Given** a school admin is managing their profile
- **When** they add a new person (management staff)
- **Then** they can enter: name, position, contact details
- **And** person page is created automatically
- **And** person appears in "People" section

#### AC-SCHOOL-006: Reply to Reviews
- **Given** a school admin views a review about their school
- **When** they tap "Reply"
- **Then** they can compose a reply (one per review)
- **And** reply is submitted for moderation
- **And** reply appears after admin approval
- **And** they cannot edit reply after submission

#### AC-SCHOOL-007: Create Custom Survey
- **Given** a school admin navigates to surveys section
- **When** they create a new survey
- **Then** they can add dynamic fields (text, rating, checkbox, etc.)
- **And** they can set survey title and description
- **And** survey is saved as draft until published

#### AC-SCHOOL-008: Upload CSV for Surveys
- **Given** a school admin has created a survey
- **When** they upload CSV file with email addresses
- **Then** CSV is parsed and validated
- **And** unique survey links are generated for each email
- **And** invitation emails are sent automatically
- **And** upload status is displayed

#### AC-SCHOOL-009: School Analytics
- **Given** a school admin views analytics dashboard
- **When** they access analytics
- **Then** they see: follower count, review count, survey participation
- **And** weighted score breakdown by categories
- **And** data is displayed in charts/graphs
- **And** data updates in real-time

### 2.6 Survey Features

#### AC-SURVEY-001: Survey Link Access
- **Given** a user receives survey invitation email
- **When** they tap the unique survey link
- **Then** survey opens in mobile app (or web if app not installed)
- **And** survey is pre-loaded with their email context
- **And** they can complete survey without login

#### AC-SURVEY-002: Survey Completion
- **Given** a user opens a survey
- **When** they complete all required fields
- **Then** they can submit the survey
- **And** submission is confirmed
- **And** they see option to "Join Scoova" after submission

#### AC-SURVEY-003: Join After Survey
- **Given** a user completes a survey
- **When** they tap "Join Scoova"
- **Then** they are redirected to sign-up flow
- **And** their email is pre-filled
- **And** they can complete registration

### 2.7 Notification Features

#### AC-NOTIF-001: Push Notification Setup
- **Given** a subscriber opens the app
- **When** app launches for first time
- **Then** permission is requested for push notifications
- **And** if granted, device token is registered
- **And** notifications are enabled by default

#### AC-NOTIF-002: Notification Preferences
- **Given** a subscriber is in settings
- **When** they configure notification preferences
- **Then** they can toggle: new reviews, profile updates, survey invitations
- **And** preferences are saved and applied immediately
- **And** changes sync across devices

#### AC-NOTIF-003: Notification Delivery
- **Given** a subscriber has notifications enabled
- **When** a followed school/people receives new review
- **Then** push notification is delivered
- **And** notification contains relevant preview information
- **And** tapping notification opens relevant screen

### 2.8 Platform Admin Features

#### AC-ADMIN-001: Review Moderation
- **Given** a platform admin views moderation queue
- **When** they see pending reviews
- **Then** they can: approve, reject, or remove reviews
- **And** they can reassign/merge reviews if duplicates
- **And** actions are logged for audit

#### AC-ADMIN-002: Subscription Management
- **Given** a platform admin views subscriptions
- **When** they manage user/school subscriptions
- **Then** they can: activate, terminate, or modify subscriptions
- **And** changes are applied immediately
- **And** affected users are notified

#### AC-ADMIN-003: School Claim Verification
- **Given** a platform admin views claim requests
- **When** they review a claim
- **Then** they can: approve or deny the claim
- **And** approved claims grant admin access to school
- **And** denied claims notify requester with reason

#### AC-ADMIN-004: Generate Reports
- **Given** a platform admin accesses reports section
- **When** they generate a report
- **Then** they can select report type: subscription trends, review volumes, survey trends
- **And** report is generated with relevant data
- **And** report can be exported (PDF/CSV)

#### AC-ADMIN-005: Platform Admin Notifications
- **Given** a platform admin has notifications enabled
- **When** a new review is submitted for moderation
- **Then** platform admin receives push notification
- **And** notification includes review preview and moderation link
- **When** a new subscription is activated (user or school)
- **Then** platform admin receives notification
- **And** notification includes subscription details
- **When** a school claim request is submitted
- **Then** platform admin receives notification
- **And** notification includes claim details and verification link
- **And** admin can configure notification preferences for each event type

---

## 3. User Journeys

### 3.1 Anonymous Reviewer Journey

**Journey:** Submit a review without creating an account

1. **Entry Point:** User opens app or lands on school/people profile
2. **Action:** Taps "Write a Review" button
3. **Selection:** Chooses reviewer type (Alumni/Educator/Parent)
4. **Selection:** Chooses review type (Short Form/Long Form) - for schools only
5. **Input:** Enters school/people name (or selects from list)
6. **Input:** Completes review questions (ratings, text, checkboxes)
7. **Submission:** Submits review
8. **Confirmation:** Sees "Thank you" message with moderation notice
9. **Option:** Sees "Unlock One Full Review" offer (if free user)
10. **Exit:** Returns to profile or home screen

**Alternative Paths:**
- If school doesn't exist: Auto-creates blank profile, continues with review
- If user wants to unlock review: Selects review to unlock, views full content

### 3.2 Free User Journey (Post-Review Unlock)

**Journey:** Submit review and unlock one full review

1. **Entry Point:** Completes anonymous review submission
2. **Offer:** Sees "Unlock One Full Review" prompt
3. **Selection:** Browses available reviews and selects one
4. **Unlock:** Selected review is unlocked for 24 hours
5. **View:** Views full review content
6. **CTA:** Sees subscription CTA to unlock all reviews permanently

### 3.3 New Subscriber Journey

**Journey:** Discover platform and subscribe

1. **Entry Point:** User opens app (not logged in)
2. **Browse:** Views school/people profiles (limited content)
3. **Interest:** Sees blurred review highlights
4. **CTA:** Taps "Subscribe to Unlock Full Reviews"
5. **Plans:** Views subscription plans (Monthly/Yearly)
6. **Selection:** Chooses plan
7. **Payment:** Completes payment via Stripe (Card/Google Pay/Apple Pay)
8. **Activation:** Subscription activated immediately
9. **Access:** Gains full access to all reviews
10. **Onboarding:** Optional onboarding tour of features

### 3.4 Subscriber Browse & Search Journey

**Journey:** Find and explore schools/people

1. **Entry Point:** Subscriber opens app (logged in)
2. **Navigation:** Taps "Browse" tab
3. **Section:** Selects "Schools" or "People" tab
4. **Search:** Uses search bar to find specific school/person
5. **Filter:** Applies location filter or "Closest to Me"
6. **Results:** Views filtered results list
7. **Selection:** Taps on a school/person
8. **Profile:** Views full profile with all reviews
9. **Action:** Taps "Follow" to receive updates
10. **Return:** Returns to browse or continues exploring

### 3.5 School Admin Claim Journey

**Journey:** Claim and manage school page

1. **Entry Point:** User views unclaimed school profile
2. **Action:** Taps "Claim This Page" button
3. **Input:** Enters school email address
4. **Verification:** Email verification process initiated
5. **Wait:** Waits for platform admin approval (or auto-verification)
6. **Notification:** Receives email/notification about claim status
7. **Approval:** Claim approved, gains admin access
8. **Subscription:** Prompted to purchase school subscription
9. **Payment:** Completes school subscription payment
10. **Access:** Gains full school admin dashboard access

### 3.6 School Admin Profile Management Journey

**Journey:** Update school profile and manage content

1. **Entry Point:** School admin logs in
2. **Dashboard:** Views school admin dashboard
3. **Profile:** Navigates to "Edit Profile"
4. **Edit:** Updates school information (name, contact, programs, facilities)
5. **Images:** Uploads new images
6. **Staff:** Adds new management staff members
7. **Submit:** Submits changes for approval
8. **Status:** Sees "Pending Approval" status
9. **Wait:** Waits for platform admin approval
10. **Publish:** Changes go live after approval

### 3.7 School Admin Survey Creation Journey

**Journey:** Create and distribute custom survey

1. **Entry Point:** School admin navigates to "Surveys" section
2. **Create:** Taps "Create New Survey"
3. **Design:** Adds survey title and description
4. **Fields:** Adds dynamic fields (text, rating, checkbox, etc.)
5. **Preview:** Previews survey layout
6. **Save:** Saves survey as draft
7. **Publish:** Publishes survey when ready
8. **Distribution:** Uploads CSV file with email addresses
9. **Send:** System generates and sends survey invitations
10. **Monitor:** Views survey responses and participation analytics

### 3.8 Survey Recipient Journey

**Journey:** Complete survey via email invitation

1. **Entry Point:** Receives survey invitation email
2. **Link:** Taps unique survey link
3. **Open:** Survey opens in mobile app (or web)
4. **Review:** Reviews survey questions
5. **Complete:** Fills out all required fields
6. **Submit:** Submits completed survey
7. **Confirmation:** Sees "Thank you" confirmation
8. **Option:** Sees "Join Scoova" option
9. **Decision:** Chooses to join or skip
10. **Exit:** Returns to app or closes

### 3.9 Platform Admin Moderation Journey

**Journey:** Moderate reviews and manage platform

1. **Entry Point:** Platform admin logs in
2. **Dashboard:** Views admin dashboard
3. **Queue:** Checks moderation queue for pending reviews
4. **Review:** Reads review content and context
5. **Decision:** Approves, rejects, or removes review
6. **Action:** Takes action (approve/reject/remove)
7. **Log:** Action is logged for audit
8. **Next:** Moves to next item in queue
9. **Claims:** Reviews school claim requests
10. **Reports:** Generates usage reports as needed

### 3.10 Notification-Driven Journey

**Journey:** Receive and act on push notification

1. **Trigger:** Followed school/people receives new review
2. **Notification:** Push notification received on device
3. **Tap:** User taps notification
4. **Open:** App opens to relevant profile
5. **View:** User views new review
6. **Action:** Can follow up with additional actions (follow, share, etc.)

---

## 4. Screen Map

### 4.1 Navigation Structure

```
App Root
├── Authentication Flow
│   ├── Splash Screen
│   ├── Onboarding (First Launch)
│   ├── Login Screen
│   │   ├── Email/Password Login
│   │   ├── Google Sign-In
│   │   ├── Apple Sign-In
│   │   └── Forgot Password
│   └── Sign Up Screen
│       ├── Email/Password Registration
│       ├── Google Sign-Up
│       └── Apple Sign-Up
│
├── Main App (Authenticated)
│   ├── Home Tab
│   │   ├── Featured Schools
│   │   ├── Recent Reviews
│   │   └── Quick Actions
│   │
│   ├── Browse Tab
│   │   ├── Schools Section
│   │   │   ├── Schools List
│   │   │   ├── School Detail
│   │   │   │   ├── Profile Info
│   │   │   │   ├── Reviews List
│   │   │   │   ├── Programs & Facilities
│   │   │   │   └── Management Staff
│   │   │   └── Search & Filter
│   │   │       ├── Search Results
│   │   │       └── Filter Options
│   │   │
│   │   └── People Section
│   │       ├── People List
│   │       ├── People Detail
│   │       │   ├── Profile Info
│   │       │   └── Reviews List
│   │       └── Search & Filter
│   │
│   ├── Write Review Tab
│   │   ├── Select Reviewer Type
│   │   ├── Select Review Type (Schools)
│   │   ├── Select School/Person
│   │   │   └── Create New School (if not found)
│   │   ├── Review Form (Short)
│   │   ├── Review Form (Long)
│   │   ├── Review Submission
│   │   └── Review Confirmation
│   │       └── Unlock One Review (Free Users)
│   │
│   ├── Notifications Tab
│   │   ├── Notifications List
│   │   └── Notification Detail
│   │
│   └── Profile Tab
│       ├── User Profile
│       │   ├── Account Info
│       │   ├── Subscription Status
│       │   ├── Following List
│       │   ├── Settings
│       │   │   ├── Notification Preferences
│       │   ├── Help & Support
│       │   └── Logout
│       │
│       └── Subscription Management
│           ├── Subscription Plans
│           ├── Payment Screen (Stripe)
│           └── Subscription Success
│
├── School Admin Flow
│   ├── School Admin Dashboard
│   │   ├── Overview Stats
│   │   ├── Recent Reviews
│   │   ├── Survey Management
│   │   └── Quick Actions
│   │
│   ├── School Profile Management
│   │   ├── Edit Profile
│   │   │   ├── Basic Info
│   │   │   ├── Contact Details
│   │   │   ├── Programs
│   │   │   ├── Facilities
│   │   │   └── Image Gallery
│   │   ├── Management Staff
│   │   │   ├── Staff List
│   │   │   └── Add/Edit Staff
│   │   └── Pending Changes Status
│   │
│   ├── Review Management
│   │   ├── Reviews List
│   │   ├── Review Detail
│   │   └── Reply to Review
│   │       └── Reply Moderation Status
│   │
│   ├── Survey Management
│   │   ├── Surveys List
│   │   ├── Create Survey
│   │   │   ├── Survey Builder
│   │   │   │   ├── Add Fields
│   │   │   │   └── Field Configuration
│   │   │   └── Preview Survey
│   │   ├── Survey Detail
│   │   │   ├── Upload CSV
│   │   │   ├── Distribution Status
│   │   │   └── Responses Analytics
│   │   └── Survey Responses
│   │
│   └── Analytics Dashboard
│       ├── Followers Analytics
│       ├── Reviews Analytics
│       ├── Survey Participation
│       └── Score Breakdown
│
├── Platform Admin Flow
│   ├── Admin Dashboard
│   │   ├── Moderation Queue
│   │   ├── Claim Requests
│   │   ├── Subscription Management
│   │   └── System Stats
│   │
│   ├── Review Moderation
│   │   ├── Moderation Queue
│   │   ├── Review Detail (Moderation View)
│   │   └── Moderation Actions
│   │       ├── Approve
│   │       ├── Reject
│   │       └── Remove/Merge
│   │
│   ├── Claim Verification
│   │   ├── Claim Requests List
│   │   ├── Claim Detail
│   │   └── Verification Actions
│   │
│   ├── Content Management
│   │   ├── Create/Edit School
│   │   ├── Create/Edit People
│   │   └── Bulk Operations
│   │
│   └── Reports
│       ├── Report Types
│       ├── Report Configuration
│       └── Report Export
│
└── Shared Screens
    ├── Subscription Screen (Accessible from multiple entry points)
    ├── Claim Page Screen (For unclaimed schools)
    ├── Survey Completion Screen (Via email link)
    ├── Image Viewer (Full screen)
    └── Web View (For external links)
```

### 4.2 Screen Inventory

#### Authentication Screens (5)
1. Splash Screen
2. Onboarding Screens (3-4 slides)
3. Login Screen
4. Sign Up Screen
5. Forgot Password Screen

#### Main App Screens (20+)
6. Home Screen
7. Browse - Schools List
8. Browse - People List
9. School Detail Screen
10. People Detail Screen
11. Search Results Screen
12. Filter Options Screen
13. Write Review - Reviewer Type Selection
14. Write Review - Review Type Selection
15. Write Review - School/Person Selection
16. Write Review - Form (Short)
17. Write Review - Form (Long)
18. Review Confirmation Screen
19. Unlock Review Selection Screen
20. Notifications List Screen
21. Notification Detail Screen
22. User Profile Screen
23. Following List Screen
24. Settings Screen
25. Notification Preferences Screen
26. Subscription Plans Screen
27. Payment Screen (Stripe)
28. Subscription Success Screen

#### School Admin Screens (15+)
29. School Admin Dashboard
30. Edit School Profile Screen
31. Image Upload/Gallery Screen
32. Management Staff List Screen
33. Add/Edit Staff Screen
34. Reviews Management Screen
35. Review Detail (Admin View)
36. Reply to Review Screen
37. Surveys List Screen
38. Create Survey Screen
39. Survey Builder Screen
40. Survey Preview Screen
41. Survey Detail Screen
42. Upload CSV Screen
43. Survey Responses Screen
44. Analytics Dashboard Screen

#### Platform Admin Screens (10+)
45. Platform Admin Dashboard
46. Moderation Queue Screen
47. Review Moderation Detail Screen
48. Claim Requests List Screen
49. Claim Verification Detail Screen
50. Create/Edit School Screen
51. Create/Edit People Screen
52. Subscription Management Screen
53. Reports Screen
54. Report Export Screen

#### Shared/Utility Screens (5+)
55. Claim Page Screen
56. Survey Completion Screen (Via link)
57. Image Viewer (Full screen)
58. Web View Screen
59. Error Screen
60. Loading Screen

### 4.3 Screen Flow Diagrams

#### Flow 1: Anonymous Review Submission
```
Home/Browse → School/People Profile → Write Review Button
→ Reviewer Type Selection → Review Type Selection (Schools)
→ School/Person Selection → Review Form → Submit
→ Confirmation → Unlock Offer (Free Users) → Return
```

#### Flow 2: Subscription Purchase
```
Any Screen (with CTA) → Subscription Plans → Select Plan
→ Payment Screen (Stripe) → Payment Processing → Success
→ Return to Previous Screen (with full access)
```

#### Flow 3: School Admin Profile Edit
```
School Admin Dashboard → Edit Profile → Update Fields
→ Upload Images → Add Staff → Submit for Approval
→ Pending Status → (Admin Approval) → Published
```

#### Flow 4: Survey Creation & Distribution
```
School Admin Dashboard → Surveys → Create Survey
→ Survey Builder → Add Fields → Preview → Publish
→ Upload CSV → Distribution → Monitor Responses
```

#### Flow 5: Browse & Filter
```
Browse Tab → Select Section (Schools/People) → Apply Filters
→ Search → Results List → Select Item → Detail Screen
→ Follow → Return to Browse
```

### 4.4 Key Screen Specifications

#### Screen: School Detail Screen
- **Header:** School name, location, follow button
- **Tabs:** Overview, Reviews, Programs, Facilities, Staff
- **Overview Tab:** Basic info, images, description
- **Reviews Tab:** 
  - For subscribers: Full reviews with filters
  - For non-subscribers: Blurred highlights + CTA
- **Programs Tab:** List of programs offered
- **Facilities Tab:** List of facilities
- **Staff Tab:** Management staff list (links to People pages)
- **Actions:** Write Review, Follow/Unfollow, Claim Page (if unclaimed)

#### Screen: Write Review Form
- **Progress Indicator:** Shows current step
- **Step 1:** Reviewer type selection (dropdown)
- **Step 2:** Review type selection (Short/Long) - Schools only
- **Step 3:** School/Person search and selection
- **Step 4:** Review questions (dynamic based on type)
  - Ratings (1-5 stars)
  - Text fields
  - Checkboxes
- **Validation:** Required fields highlighted
- **Submit Button:** Disabled until all required fields completed

#### Screen: Subscription Plans
- **Layout:** Card-based plan display
- **Plans:** Monthly and Yearly side-by-side
- **Features:** List of benefits for each plan
- **Pricing:** Clear pricing display
- **CTA:** "Subscribe" button for each plan
- **Info:** Terms and conditions link

#### Screen: School Admin Dashboard
- **Stats Cards:** Followers, Reviews, Surveys, Score
- **Quick Actions:** Edit Profile, Create Survey, View Analytics
- **Recent Activity:** Latest reviews, survey responses
- **Navigation:** Tabs for Profile, Reviews, Surveys, Analytics

#### Screen: Moderation Queue (Platform Admin)
- **Filters:** Pending, Approved, Rejected
- **List View:** Review preview with key info
- **Actions:** Quick approve/reject buttons
- **Detail View:** Full review content, context, moderation actions

---

## Appendix: Feature Dependencies

### Critical Dependencies
- Stripe SDK integration for payments
- Firebase/APNs for push notifications
- Google Sign-In SDK
- Apple Sign-In SDK
- Geolocation services for "Closest to Me"
- Image picker and upload functionality
- CSV parsing for survey distribution

### Backend API Requirements
- RESTful API for all data operations
- WebSocket/SSE for real-time updates
- File upload endpoints for images/CSV
- Payment webhook handling
- Email service integration for surveys

---

**End of Feature Specification Document**

