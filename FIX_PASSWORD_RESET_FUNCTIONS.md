# 🔧 Fix Password Reset Functions

## 🚨 **Issue Identified**

The mobile app is getting "User not found or no security question set" because:

1. **Function name mismatch**: App calls `lookup_user_security_question` but database has `get_security_question_by_email`
2. **Return format mismatch**: App expects JSON object but function returns table
3. **Missing functions**: Some functions the app calls don't exist

## ✅ **Solution: Update Database Functions**

### **Step 1: Run the Fixed Functions**

1. **Open Supabase Dashboard**: https://supabase.com/dashboard/project/qchjdsowtzppajcdkuin
2. **Go to SQL Editor** (left sidebar)
3. **Copy and paste** the content from `supabase_function_password_reset_fixed.sql`
4. **Click "Run"** to execute the SQL

### **Step 2: Verify Functions Work**

After running the SQL, test the functions:

```sql
-- Test 1: Check if user lookup works
SELECT lookup_user_security_question('sam@gmail.com');

-- Test 2: Check if security answer verification works  
SELECT verify_security_answer('sam@gmail.com', 'your_answer');

-- Test 3: Check if request creation works
SELECT create_password_recovery_request('sam@gmail.com', true);
```

## 🔍 **What the Fixed Functions Do**

### **1. `lookup_user_security_question(email)`**
- ✅ **Finds user** in `auth.users` by email
- ✅ **Gets security question** from `public.users` table
- ✅ **Returns JSON** format the app expects:
  ```json
  {
    "user_id": "uuid",
    "email": "user@email.com", 
    "security_question": "What was your first pet's name?"
  }
  ```

### **2. `verify_security_answer(email, answer)`**
- ✅ **Finds user** by email
- ✅ **Compares answers** (case-insensitive)
- ✅ **Returns boolean** (true/false)

### **3. `create_password_recovery_request(email, verified)`**
- ✅ **Creates request** in `password_recovery_requests` table
- ✅ **Includes user details** (name, phone, security question)
- ✅ **Sets status** to 'pending'
- ✅ **Returns boolean** (true/false)

## 🎯 **After Running the Fix**

### **Test the Mobile App:**
1. **Run the app**: `flutter run`
2. **Go to forgot password** page
3. **Enter email**: `sam@gmail.com` (or any registered user)
4. **Should now show** the security question instead of error

### **Check Admin Interface:**
1. **Open** `admin_interface/index.html` in browser
2. **Should see** the password reset request
3. **Can process** the request normally

## 🔧 **If Still Having Issues**

### **Check User Data:**
Make sure the user has security question data:

```sql
-- Check if user exists and has security question
SELECT 
  au.email,
  u.security_question,
  u.security_answer
FROM auth.users au
LEFT JOIN public.users u ON au.id = u.id  
WHERE au.email = 'sam@gmail.com';
```

### **Check Function Permissions:**
```sql
-- Verify functions have correct permissions
SELECT routine_name, routine_type 
FROM information_schema.routines 
WHERE routine_name IN (
  'lookup_user_security_question',
  'verify_security_answer', 
  'create_password_recovery_request'
);
```

## ✅ **Expected Result**

After running the fixed functions:
- ✅ **Mobile app** will find users and show security questions
- ✅ **Security verification** will work correctly  
- ✅ **Password reset requests** will be created successfully
- ✅ **Admin interface** will show the requests

**The password reset flow should work end-to-end!** 🎉