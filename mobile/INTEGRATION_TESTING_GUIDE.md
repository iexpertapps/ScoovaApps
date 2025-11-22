# Integration Testing Guide

This guide provides step-by-step instructions for testing all implemented features with your backend API.

## Prerequisites

1. ✅ Backend API is running and accessible
2. ✅ Environment variables are configured
3. ✅ Code generation completed
4. ✅ All dependencies installed

## Environment Configuration

### Setting Environment Variables

Since the app uses `String.fromEnvironment`, you need to pass environment variables at compile time using `--dart-define` flags.

#### For Development/Testing:

```bash
flutter run \
  --dart-define=API_BASE_URL=https://api.scoovapro.com/api/v1 \
  --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_your_key \
  --dart-define=GOOGLE_CLIENT_ID=your-google-client-id \
  --dart-define=APPLE_CLIENT_ID=com.scoova.app
```

#### For iOS:

```bash
flutter run -d ios \
  --dart-define=API_BASE_URL=https://api.scoovapro.com/api/v1 \
  --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_your_key \
  --dart-define=GOOGLE_CLIENT_ID=your-google-client-id \
  --dart-define=APPLE_CLIENT_ID=com.scoova.app
```

#### For Android:

```bash
flutter run -d android \
  --dart-define=API_BASE_URL=https://api.scoovapro.com/api/v1 \
  --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_your_key \
  --dart-define=GOOGLE_CLIENT_ID=your-google-client-id \
  --dart-define=APPLE_CLIENT_ID=com.scoova.app
```

### Creating a Launch Script

Create a file `scripts/run_with_env.sh`:

```bash
#!/bin/bash
flutter run \
  --dart-define=API_BASE_URL=${API_BASE_URL:-https://api.scoovapro.com/api/v1} \
  --dart-define=STRIPE_PUBLISHABLE_KEY=${STRIPE_PUBLISHABLE_KEY:-pk_test_your_key} \
  --dart-define=GOOGLE_CLIENT_ID=${GOOGLE_CLIENT_ID:-your-google-client-id} \
  --dart-define=APPLE_CLIENT_ID=${APPLE_CLIENT_ID:-com.scoova.app}
```

Make it executable:
```bash
chmod +x scripts/run_with_env.sh
```

## Testing Checklist

### 1. Claims Management Screen

**Test Steps:**
1. Login as an admin user
2. Navigate to Admin Dashboard (`/admin`)
3. Click on "Schools" tab
4. Click "View Claims" button
5. Verify claims list loads
6. Test filtering by status (Pending/Approved/Rejected)
7. Test approve action on a pending claim
8. Test reject action on a pending claim
9. Verify claim status updates after action

**Expected Results:**
- ✅ Claims list displays correctly
- ✅ Status filter works
- ✅ Approve/Reject actions succeed
- ✅ UI updates reflect changes
- ✅ Error handling works for failed requests

**API Endpoints to Verify:**
- `GET /admin/claim-requests/` - Should return list of claims
- `POST /admin/claim-requests/{id}/verify/` - Should approve/reject claim

**Test Data:**
- Create test claim requests in backend
- Ensure at least one pending claim exists

---

### 2. Google Sign In

**Test Steps:**
1. Navigate to Login screen
2. Click "Sign in with Google" button
3. Complete Google authentication flow
4. Verify user is logged in
5. Check that tokens are stored
6. Verify device registration occurred

**Expected Results:**
- ✅ Google sign-in dialog appears
- ✅ Authentication completes successfully
- ✅ User is redirected to dashboard
- ✅ Access token and refresh token are stored
- ✅ Device info is sent to backend

**API Endpoints to Verify:**
- `POST /auth/oauth/google/` - Should accept access_token and device info
- Should return user data and tokens

**Prerequisites:**
- Google OAuth client ID configured
- Google Sign-In enabled in Google Cloud Console
- Backend OAuth endpoint working

**Troubleshooting:**
- If sign-in fails, check Google Client ID configuration
- Verify backend accepts device info in request
- Check network logs for API errors

---

### 3. Apple Sign In

**Test Steps:**
1. Navigate to Login screen (iOS/macOS only)
2. Click "Sign in with Apple" button
3. Complete Apple authentication flow
4. Verify user is logged in
5. Check that tokens are stored
6. Verify device registration occurred

**Expected Results:**
- ✅ Apple sign-in dialog appears
- ✅ Authentication completes successfully
- ✅ User is redirected to dashboard
- ✅ Access token and refresh token are stored
- ✅ Device info is sent to backend

**API Endpoints to Verify:**
- `POST /auth/oauth/apple/` - Should accept identity_token, authorization_code, and device info
- Should return user data and tokens

**Prerequisites:**
- Apple Sign In configured in Apple Developer Portal
- Backend OAuth endpoint working
- iOS/macOS device or simulator

**Troubleshooting:**
- Apple Sign In only works on iOS/macOS
- Verify Apple Client ID matches bundle ID
- Check backend accepts Apple OAuth tokens

---

### 4. Email Verification

**Test Steps:**
1. Register a new user or trigger email verification
2. Receive verification token (from email or test endpoint)
3. Call verification with token
4. Verify AuthBloc handles VerifyEvent
5. Check that verification succeeds
6. Verify user status updates

**Expected Results:**
- ✅ Verification token is accepted
- ✅ AuthBloc emits correct states
- ✅ User email is verified
- ✅ Error handling works for invalid tokens

**API Endpoints to Verify:**
- `POST /auth/verify-email/` or similar endpoint
- Should accept token and verify email

**Test Data:**
- Use a valid verification token from backend
- Test with invalid/expired token for error handling

---

### 5. Follow/Unfollow School

**Test Steps:**
1. Login as a regular user
2. Navigate to a school profile
3. Click "Follow" button
4. Verify school is followed
5. Check follow status
6. Click "Unfollow" button
7. Verify school is unfollowed
8. Check follow status again

**Expected Results:**
- ✅ Follow action succeeds
- ✅ Unfollow action succeeds
- ✅ Follow status check returns correct value
- ✅ UI updates to reflect follow status
- ✅ Error handling works

**API Endpoints to Verify:**
- `POST /schools/{id}/follow/` - Should follow school
- `DELETE /schools/{id}/follow/` - Should unfollow school
- `GET /schools/{id}/follow/` - Should return follow status

**Test Data:**
- Use a valid school ID
- Ensure user is authenticated

---

### 6. Payment Processing (Stripe)

**Test Steps:**
1. Navigate to subscription screen
2. Select a subscription plan
3. Navigate to payment screen
4. Enter test card details:
   - Card Number: `4242 4242 4242 4242`
   - Expiry: `12/25`
   - CVV: `123`
   - Name: `Test User`
5. Click "Complete Payment"
6. Verify payment method is created
7. Verify subscription is created
8. Check subscription status

**Expected Results:**
- ✅ Card input formatting works
- ✅ Payment method is created via Stripe
- ✅ Subscription is created successfully
- ✅ Success screen appears
- ✅ Error handling works for failed payments

**API Endpoints to Verify:**
- Stripe API - Payment method creation
- `POST /subscriptions/subscriptions/` - Should create subscription with payment method ID

**Test Cards (Stripe Test Mode):**
- Success: `4242 4242 4242 4242`
- Decline: `4000 0000 0000 0002`
- Requires Auth: `4000 0025 0000 3155`

**Prerequisites:**
- Stripe publishable key configured
- Stripe test mode enabled
- Backend subscription endpoint working

**Troubleshooting:**
- Verify Stripe key is correct
- Check Stripe dashboard for payment attempts
- Verify backend processes payment method correctly

---

## API Endpoint Verification

Before testing, verify these endpoints exist and work:

### Admin Endpoints
- ✅ `GET /admin/claim-requests/` - List claims
- ✅ `POST /admin/claim-requests/{id}/verify/` - Approve/reject claim

### Auth Endpoints
- ✅ `POST /auth/oauth/google/` - Google OAuth
- ✅ `POST /auth/oauth/apple/` - Apple OAuth
- ✅ `POST /auth/verify-email/` - Email verification

### School Endpoints
- ✅ `POST /schools/{id}/follow/` - Follow school
- ✅ `DELETE /schools/{id}/follow/` - Unfollow school
- ✅ `GET /schools/{id}/follow/` - Check follow status

### Subscription Endpoints
- ✅ `POST /subscriptions/subscriptions/` - Create subscription

## Common Issues & Solutions

### Issue: Environment variables not loading
**Solution:** Use `--dart-define` flags when running the app

### Issue: OAuth not working
**Solution:** 
- Verify client IDs are correct
- Check OAuth redirect URLs
- Ensure backend endpoints are accessible

### Issue: Payment fails
**Solution:**
- Use Stripe test keys
- Verify test card numbers
- Check Stripe dashboard for errors

### Issue: API calls failing
**Solution:**
- Verify API base URL is correct
- Check network connectivity
- Verify authentication tokens
- Check backend logs

## Testing Best Practices

1. **Start with Happy Path**: Test successful flows first
2. **Test Error Handling**: Verify error states work correctly
3. **Test Edge Cases**: Empty lists, network failures, etc.
4. **Verify UI Updates**: Ensure UI reflects state changes
5. **Check Logs**: Monitor console and network logs
6. **Test on Real Devices**: Simulators may behave differently

## Post-Testing Checklist

After completing all tests:

- [ ] All features work as expected
- [ ] Error handling is robust
- [ ] UI updates correctly
- [ ] No console errors
- [ ] Network requests succeed
- [ ] Tokens are stored securely
- [ ] Device registration works
- [ ] Payment processing works
- [ ] OAuth flows complete successfully

## Next Steps After Testing

1. **Fix any issues found** during testing
2. **Update documentation** with any changes
3. **Deploy to staging** environment
4. **Perform UAT** (User Acceptance Testing)
5. **Deploy to production** when ready

---

**Note**: This guide assumes your backend API is running and accessible. Adjust API endpoints and test data based on your actual backend implementation.

