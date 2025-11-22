# Testing Quick Start Guide

## 🚀 Quick Setup

### 1. Check Environment Configuration

```bash
dart scripts/check_environment.dart
```

### 2. Set Environment Variables

Create a `.env` file or export variables:

```bash
export API_BASE_URL="https://api.scoovapro.com/api/v1"
export STRIPE_PUBLISHABLE_KEY="pk_test_your_key"
export GOOGLE_CLIENT_ID="536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com"
export APPLE_CLIENT_ID="com.scoova.app"
```

### 3. Run App with Environment

```bash
# Using the helper script
./scripts/run_with_env.sh

# Or manually
flutter run \
  --dart-define=API_BASE_URL=https://api.scoovapro.com/api/v1 \
  --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_your_key \
  --dart-define=GOOGLE_CLIENT_ID=536645491525-n8iee6i5ckmobq0usoh59rkc0bh8p2sb.apps.googleusercontent.com \
  --dart-define=APPLE_CLIENT_ID=com.scoova.app
```

## ✅ Testing Checklist

### Claims Management
- [ ] Admin Dashboard → Schools Tab → View Claims
- [ ] Filter by status (Pending/Approved/Rejected)
- [ ] Approve a pending claim
- [ ] Reject a pending claim

### Google Sign In
- [ ] Login screen → Sign in with Google
- [ ] Complete OAuth flow
- [ ] Verify user logged in
- [ ] Check tokens stored

### Apple Sign In
- [ ] Login screen → Sign in with Apple (iOS/macOS only)
- [ ] Complete OAuth flow
- [ ] Verify user logged in

### Email Verification
- [ ] Trigger verification flow
- [ ] Use verification token
- [ ] Verify success

### Follow/Unfollow School
- [ ] School profile → Follow button
- [ ] Verify follow status
- [ ] Unfollow button
- [ ] Verify unfollow status

### Payment Processing
- [ ] Subscription screen → Select plan
- [ ] Payment screen → Enter card: `4242 4242 4242 4242`
- [ ] Complete payment
- [ ] Verify subscription created

## 🔧 Troubleshooting

**Environment variables not working?**
- Use `--dart-define` flags when running
- Check with `dart scripts/check_environment.dart`

**OAuth not working?**
- Verify client IDs are correct
- Check backend endpoints

**Payment failing?**
- Use Stripe test keys
- Use test card: `4242 4242 4242 4242`

## 📚 Full Documentation

See `INTEGRATION_TESTING_GUIDE.md` for detailed testing instructions.

