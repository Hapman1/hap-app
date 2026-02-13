# Admin Interface Setup Guide

## Overview

I've created a simple web-based admin interface that allows you to securely manage password reset requests. This interface uses Supabase's Admin API to reset passwords without storing them in recoverable format.

## 🚀 Setup Steps

### Step 1: Get Your Supabase Service Role Key

1. Go to your Supabase dashboard: https://supabase.com/dashboard/project/qchjdsowtzppajcdkuin
2. Click **Settings** (gear icon) in the left sidebar
3. Click **API** under Settings
4. Copy the **service_role** key (NOT the anon key!)
5. **IMPORTANT:** Keep this key secret - it has admin privileges

### Step 2: Configure the Admin Interface

1. Open `admin_interface/index.html`
2. Find this line (around line 200):
   ```javascript
   const SUPABASE_SERVICE_KEY = 'YOUR_SERVICE_ROLE_KEY_HERE';
   ```
3. Replace `YOUR_SERVICE_ROLE_KEY_HERE` with your actual service role key
4. Save the file

### Step 3: Run the Database Migration

Make sure you've run the password recovery requests migration:
```sql
-- Run this in Supabase SQL Editor if not done already
-- File: supabase_migration_password_recovery_requests.sql
```

### Step 4: Open the Admin Interface

1. Open `admin_interface/index.html` in your web browser
2. You should see the admin dashboard
3. It will show all password reset requests from your mobile app

## 🎯 How It Works

### User Flow (Mobile App):
1. User clicks "Forgot Password?" on login
2. Enters email address
3. Answers security question correctly
4. System creates a password recovery request
5. User sees: "Request submitted, you'll get your password via email within 24 hours"

### Admin Flow (Web Interface):
1. You open the admin interface in your browser
2. See all pending password reset requests
3. Click "Reset Password" for a request
4. System generates a secure temporary password
5. System updates the user's password in Supabase
6. You copy the password and email it to the user
7. Mark the request as completed

## 📊 Admin Interface Features

### Dashboard Stats:
- **Pending Requests** - How many need your attention
- **Completed Today** - How many you've processed today
- **Total Requests** - All-time request count

### Request Management:
- **User Details** - Name, email, phone, security question
- **Request Time** - When they requested (e.g., "2h ago")
- **Status** - Pending or Completed
- **One-Click Reset** - Generate new password instantly

### Password Generation:
- **Secure Passwords** - 12 characters, mixed case, numbers, symbols
- **Copy Button** - Easy copying for emailing to users
- **Auto-Update** - Password is immediately active in Supabase

## 🔒 Security Features

✅ **Service Role Key** - Uses Supabase's secure admin API
✅ **No Password Storage** - Passwords are never stored, only generated
✅ **Audit Trail** - All actions are logged with timestamps
✅ **Identity Verification** - Users must answer security questions
✅ **Secure Generation** - Cryptographically secure password generation

## 📧 Email Template for Users

When you reset a password, send this email:

```
Subject: Hapmasent - Your New Password

Hello [Name],

Your password has been reset as requested.

New Password: [GENERATED_PASSWORD]

Please login to the Hapmasent app and change this password immediately in your profile settings.

If you didn't request this, please contact us immediately.

Best regards,
Hapmasent Team
support@hapmasent.com
```

## 🛠️ Troubleshooting

### "Error loading requests"
- Check that you've run the database migration
- Verify your service role key is correct
- Check browser console for detailed errors

### "Error resetting password"
- Verify the service role key has admin permissions
- Check that the user exists in Supabase Auth
- Look at Supabase logs for detailed errors

### Interface not loading
- Make sure you're opening the HTML file in a modern browser
- Check browser console for JavaScript errors
- Verify internet connection (needs to connect to Supabase)

## 📱 Mobile App Changes

The mobile app now:
- ✅ Keeps security question verification
- ✅ Creates password recovery requests instead of trying to reset directly
- ✅ Shows professional "request submitted" message
- ✅ Tells users to expect email within 24 hours

## 🎉 Benefits

### For You:
- ✅ Simple web interface - no technical setup needed
- ✅ Full control over password resets
- ✅ See all requests in one place
- ✅ Generate secure passwords instantly
- ✅ Track completion status

### For Users:
- ✅ Professional experience
- ✅ Identity verification through security questions
- ✅ Clear expectations (24-hour response)
- ✅ Secure password generation

### For Security:
- ✅ No passwords stored anywhere
- ✅ Admin API ensures security
- ✅ Audit trail for compliance
- ✅ Identity verification required

## 🚀 Ready to Use!

1. Get your service role key from Supabase
2. Update the admin interface with your key
3. Open the HTML file in your browser
4. Start processing password reset requests!

The system is now complete and secure. Users can request password resets through the mobile app, and you can process them through the web interface.