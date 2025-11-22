**Software Requirements Specification (SRS) Template**

**Project Name:  Scoova**

** Version:** 1.0

** Author(s):** Kevin Shepherd

** Date:** 22/09/2025

1.  **Introduction**

**1.1 Purpose**

The purpose of the programme is to provide a comprehensive online
platform for staff, parents, and alumni to review and explore
international schools worldwide, and the management staff they employ.
All reviews will be completely anonymous with no ability to be tracked
back to individuals.

**1.2 Scope**

The programme enables alumni, parents, and educators to find, compare,
and review international schools. Schools can create profiles, reply to
reviews and share their programs and facilities and send pulse surveys.

**1.3 Definitions, Acronyms, and Abbreviations**

- **SRS**: Software Requirements Specification

- **UI:** User Interface

- **Admin:** Platform administrator

- **Reviewer**: Any user (logged in or not) who submits a review without
  account tracking

- **Survey Recipient**: A user who receives an email invitation to fill
  out a school survey.

**1.5 Overview**

The document details the overall design, functional requirements, and
interfaces for the platform.

1.  **Overall Description**

**2.1 Product Perspective**

- **The programme is a standalone web/ios/android application.**

**2.2 Product Functions**

**Reviews:**

- Anyone can post a review without logging in. (**Confirmed**)

- Reviews are anonymous and not linked to accounts (cannot be
  edited/deleted). (**Confirmed**)

- All reviews must be moderated by admins before publishing. SLA = 2
  days (not strict).

- Reviews cannot be edited or deleted by users after posting.

- Reviews will be tagged by reviewer type (Alumni, Educator, Parent)
  selected from a drop-down menu.

- Non-subscribers can see ‘highlights’ from reviews **with a CTA to
  subscribe to unlock full review**. (**New**)

- Two types of reviews for schools: **short and long forms** (different
  sets of static questions). (**New**)

- People have only one type of review. (**New**)

- Review questions are standardized (ratings, text, checkboxes) and
  static across all entities. (**New**)

- If a reviewer enters a new school not in the system, the platform
  auto-creates a **blank profile page** (name) and notifies admin.
  (**New**). Admin have the ability to add further details to school
  profile pages.

- Admins can reassign/merge reviews if duplicates or errors occur.
  (**New**)

**Subscriptions:**

- Required to read/view reviews and access platform features.

- Options: monthly or yearly subscription.

- Payment gateway (needed from the client, which they want to
  integrate).

- Subscription types: individual (users), schools.

**General Users (Subscribers):**

- Can search and browse schools, and people (two **separate sections**).
  (**New**)

- Filters available: location, closest to me, name, etc. (**New**)

- Can follow schools/people to receive updates.

- Receive push notifications based on preferences (new reviews, profile
  updates).

- Reviews are visible in full (unlocked) to subscribers. (**New**)

**Reviewers (Free Users):**

- Can submit reviews without account/login. (**New**)

- Cannot see full reviews unless they subscribe. (**New**)

- Cannot track, edit, or delete their reviews. (**New**)

- If free users post a review they get the option to unlock one full
  review

**School Admins (Paid School Membership):**

- Can create and update their school profile (name, contact details,
  programs, facilities, management staff).

- Can upload images (static profile layout). (**Clarified**)

- Reviews about the school appear automatically on the school profile.

- Can reply once to reviews about their school (reply subject to
  moderation). (**Clarified**)

- **(New )** Can create **custom surveys** with dynamic fields.

- **(New)** Can upload **CSV of emails** to distribute surveys.

- **(New)** System sends survey invitation emails with unique links.

- **(New)** Recipients can complete surveys via web/mobile.

- **(New)** Survey respondents can optionally join Scoova as general
  users.

**Claim This Page (Schools):**

- Schools  created automatically via reviews start with no admin.
  (**New**)

- To take control, they must click **“Claim this Page”** and subscribe.
  (**New**)

- Verification requires a **school/business email**. (**New**)

- Platform admin manually verifies claim requests (approve/deny).
  (**New**)

- Auto-verification may occur for certain emails
  (e.g., admin@school.com). (**New**)

**People Pages:**

- Represent senior school management staff only. (**New**)

- Added by school admins in their profile.

- People can be reviewed but **cannot manage their profiles**. (**New**)

**Analytics & Reporting:**

- Schools: analytics on followers, number of reviews,survey
  participation weighted score breakdown by categories.

- Admins: subscription trends (all types), review volumes, survey
  trends, interaction analytics.

**Platform Admins:**

- Moderate all reviews (approve, reject, remove).

- Manage school /user subscriptions (activate, terminate).

- Reply to any review across the platform.

- Update or create new school, or people pages.

- Generate usage reports.

- Receive notifications for new reviews (for moderation), new
  subscriptions (users, schools, products).

**Future Features (Post-MVP):**

- AI review summary intergration

- AI support for global language options

- Compare two schools side by side

**2.3 User Classes and Characteristics**

- Platform Admins: Moderate content and ensure compliance.

- **Reviewers:** Can submit reviews without login; cannot view reviews.
  (**New**)

- **Subscribers (Users):** Gain full access after subscribing; can
  browse, follow, filter, and receive push notifications.

- **School Admins: **Moderate reviews/replies, manage subscriptions,
  verify school claims, maintain data integrity, manage surveys, and
  generate reports

- **Platform Admins:** Moderate reviews, manage subscriptions, verify
  school claims, maintain data integrity, and generate reports.

- **People (Reviewed Staff):** Senior management, reviewed but not
  profile managers. (**New**)

- **Survey Recipients:** Users invited to fill out surveys via email;
  can later join as subscribers.(**New**)

**2.4 Operating Environment**

- Web-based platform compatible with latest versions of Chrome, Firefox,
  Safari, and Edge.

- App version for iOS and Android with notification ability

- Mobile-friendly interface for iOS and Android devices in mobile web
  browsers

**2.5 Design and Implementation Constraints**

- All data must be kept in the UK

- Must comply with GDPR and local data protection laws.

- Reviews are permanently anonymous (no linkage to user accounts).

- School profile updates require admin approval before publishing.

- All reviews must be approved by admin

- **Replies from school/product admins also require
  moderation.** (**New**)

**2.6 Assumptions and Dependencies**

- Users have internet access and modern browsers.

- Schools will provide accurate information for profiles.

- Push notification services will be required for mobile apps.

- Payment gateway integration via **Stripe**. (**New**)

- Stripe must support Google Pay, Apple Pay, debit/credit cards.
  (**New**)

- Google Developer and Apple Developer accounts required for
  authentication and app distribution. (**New**)

- CSV email upload capability for surveys.

<table style="width:40%;">
<colgroup>
<col style="width: 8%" />
<col style="width: 13%" />
<col style="width: 8%" />
<col style="width: 9%" />
</colgroup>
<thead>
<tr>
<th></th>
<th></th>
<th></th>
<th style="text-align: left;"> </th>
</tr>
</thead>
<tbody>
</tbody>
</table>

**3. External Interface Requirements**

> **Authentication:**

- Email/Username + Password login.

- Google login. (**New**)

- Apple login. (**New**)

> **Notifications:** Push notifications only.
>
> **Content Upload:** Images supported (static profile uploads).
> Videos/documents may be a future scope.

**Surveys (New):**

- Admin creates custom survey fields.

- CSV of emails uploaded for survey invitations.

- System generates and sends survey links.

- Recipients open via web/mobile and submit responses.

> **Integrations:** Stripe payment gateway with Google Pay and Apple
> Pay. (**New**)

**4. Non-Functional Requirements**

- **Performance:** System should handle high volume of reviews and
  concurrent subscriptions.

- **Scalability:** Must scale to thousands of schools, products, and
  users over 3–5 years.

- **Security:** Encrypted storage of all data, anonymized review
  handling, GDPR compliance.

- **Verification:** Claiming schools/products requires verified email
  and admin approval. (**New**)

- **Usability:** Simple, intuitive UI for all user roles. Mobile-first
  design.

- **Availability:** 99% uptime target.

- **Backup & Recovery:** Daily backups, disaster recovery plan in place.

**5. System Features**

- Anonymous review posting without login.

- Subscription-based access to content (reviews blurred for
  non-subscribers). (**New**)

- School dashboards with analytics (reviews + surveys).

- Push notification system.

- Weighted review scoring with breakdown by categories.

- Admin dashboard for moderation, reporting, survey management,
  verification.(**Expanded**)

- Claim Page workflow for schools. (**New**)

- Custom survey system with CSV upload and email invitations.
