# Database Migration Guide

## 🔄 **Migration Scripts for Existing Database**

Since you've already run the initial `supabase_schema.sql`, use these migration scripts to update your existing database with the new dynamic merchant features.

### **Migration Order**

Run these scripts in the following order in your Supabase SQL Editor:

#### **1. Tier Migration (Optional)**
```sql
-- File: supabase_migration_tiers.sql
-- Updates tier names and slot counts
```
**What it does:**
- Changes "Dawn Plus" to "Dusk"
- Ensures both tiers have 50 available slots

#### **2. Merchant Migration (Required)**
```sql
-- File: supabase_migration_merchants.sql
-- Updates merchant table structure and data
```
**What it does:**
- Adds `tier_id` and `display_order` columns
- Updates merchant bank details to Opay accounts
- Links merchants to specific tiers
- Updates RLS policies
- Creates performance indexes

### **Step-by-Step Migration Process**

#### **Step 1: Backup Your Data**
Before running migrations, backup your existing data:
```sql
-- Create backup tables (optional)
CREATE TABLE merchants_backup AS SELECT * FROM merchants;
CREATE TABLE tiers_backup AS SELECT * FROM tiers;
```

#### **Step 2: Run Tier Migration**
1. Open Supabase SQL Editor
2. Copy and paste content from `supabase_migration_tiers.sql`
3. Execute the script
4. Verify results:
```sql
SELECT name, minimum_investment, available_slots FROM tiers;
```

#### **Step 3: Run Merchant Migration**
1. Copy and paste content from `supabase_migration_merchants.sql`
2. Execute the script
3. Verify results:
```sql
SELECT m.name, m.bank_name, m.account_number, t.name as tier_name 
FROM merchants m 
JOIN tiers t ON m.tier_id = t.id 
ORDER BY t.name, m.display_order;
```

### **Expected Results After Migration**

#### **Tiers Table**
```
| name | minimum_investment | available_slots |
|------|-------------------|-----------------|
| Dawn | 25000            | 50              |
| Dusk | 50000            | 50              |
```

#### **Merchants Table**
```
| name              | bank_name | account_number | tier_name | display_order |
|-------------------|-----------|----------------|-----------|---------------|
| Aminat Lawal      | Opay      | 8165407224     | Dawn      | 1             |
| Collins Anifowose | Opay      | 7011226939     | Dawn      | 2             |
| Edima Joy         | Opay      | 8165407224     | Dawn      | 3             |
| Aminat Lawal      | Opay      | 8165407224     | Dusk      | 1             |
| Collins Anifowose | Opay      | 7011226939     | Dusk      | 2             |
| Edima Joy         | Opay      | 8165407224     | Dusk      | 3             |
```

### **Verification Queries**

After running migrations, use these queries to verify everything is working:

#### **Check Tier-Merchant Relationships**
```sql
SELECT 
    t.name as tier_name,
    COUNT(m.id) as merchant_count,
    STRING_AGG(m.name, ', ' ORDER BY m.display_order) as merchants
FROM tiers t
LEFT JOIN merchants m ON t.id = m.tier_id AND m.is_active = true
GROUP BY t.id, t.name
ORDER BY t.minimum_investment;
```

#### **Check Merchant Details**
```sql
SELECT 
    m.name,
    m.whatsapp_number,
    m.email,
    m.bank_name,
    m.account_number,
    m.account_name,
    t.name as tier_name,
    m.display_order
FROM merchants m
JOIN tiers t ON m.tier_id = t.id
WHERE m.is_active = true
ORDER BY t.name, m.display_order;
```

### **Troubleshooting**

#### **If Migration Fails**
1. **Foreign Key Error**: Ensure tiers exist before running merchant migration
2. **Duplicate Data**: Clear existing merchants first (script handles this)
3. **Permission Error**: Ensure you have admin access to Supabase

#### **Rollback (If Needed)**
```sql
-- Restore from backup (if created)
DELETE FROM merchants;
INSERT INTO merchants SELECT * FROM merchants_backup;

-- Or manually revert changes
ALTER TABLE merchants DROP COLUMN IF EXISTS tier_id;
ALTER TABLE merchants DROP COLUMN IF EXISTS display_order;
```

### **Post-Migration Steps**

#### **1. Test the App**
- Run `flutter pub get` to ensure dependencies are updated
- Test merchant loading in tier details
- Verify payment flow with new bank details

#### **2. Admin Management**
You can now manage merchants dynamically:

**Add New Merchant:**
```sql
INSERT INTO merchants (name, whatsapp_number, email, bank_name, account_number, account_name, tier_id, display_order)
SELECT 'New Merchant', '08012345678', 'new@email.com', 'Opay', '1234567890', 'New Merchant Name', t.id, 4
FROM tiers t WHERE t.name = 'Dawn';
```

**Update Merchant Bank Details:**
```sql
UPDATE merchants 
SET bank_name = 'New Bank', account_number = '9876543210'
WHERE name = 'Merchant Name';
```

**Deactivate Merchant:**
```sql
UPDATE merchants SET is_active = false WHERE name = 'Merchant Name';
```

## ✅ **Migration Complete**

After running these migrations, your Hapmasent app will have:
- ✅ Dynamic merchant management per tier
- ✅ Real-time merchant updates
- ✅ Correct Opay bank account details
- ✅ Proper tier-merchant relationships
- ✅ Enhanced security with updated RLS policies

The app will automatically fetch merchants from the database and update in real-time when you make changes!