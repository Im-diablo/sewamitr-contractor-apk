# Worker App Setup Guide

## Quick Start

### Step 1: Copy Supabase Credentials
1. Open your main app's `.env` file
2. Copy the `SUPABASE_URL` and `SUPABASE_ANON_KEY`
3. Paste them into `Worker apk/worker_app/.env`

Example:
```env
SUPABASE_URL=https://xxxxxxxxxxxxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### Step 2: Install Dependencies
```bash
cd "c:\Users\adit2\Document\SM Apps\Worker apk\worker_app"
flutter pub get
```

### Step 3: Test the App
```bash
flutter run
```

### Step 4: Build APK
```bash
flutter build apk --release
```

The APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

---

## Database Setup

### Required Table Columns

Make sure your `issues` table has these columns:

```sql
-- Add assigned_to column if it doesn't exist
ALTER TABLE issues 
ADD COLUMN IF NOT EXISTS assigned_to UUID REFERENCES auth.users(id);

-- Add update_logs column if it doesn't exist
ALTER TABLE issues 
ADD COLUMN IF NOT EXISTS update_logs JSONB DEFAULT '[]'::jsonb;

-- Add index for faster queries
CREATE INDEX IF NOT EXISTS idx_issues_assigned_to 
ON issues(assigned_to);
```

### Update Logs Structure

The `update_logs` column stores an array of updates:

```json
[
  {
    "worker_id": "uuid-here",
    "description": "Fixed the pothole",
    "image_urls": ["url1", "url2"],
    "progress": 50,
    "status": "in_progress",
    "timestamp": "2025-11-28T10:00:00Z"
  }
]
```

---

## Assigning Issues to Workers

### Option 1: Manual Assignment (SQL)
```sql
UPDATE issues 
SET assigned_to = 'worker-user-id-here'
WHERE id = 'issue-id-here';
```

### Option 2: Admin Panel (Future Feature)
Create an admin panel in the main app to assign issues to workers.

### Option 3: Automatic Assignment (Future Feature)
Implement logic to auto-assign based on:
- Worker location
- Worker workload
- Issue category
- Issue priority

---

## Worker Account Setup

### Create Worker Accounts

Workers use the same authentication system as regular users.

1. **Sign up workers** through the main app or Supabase dashboard
2. **Mark them as workers** (optional: add a `role` field to users table)
3. **Assign issues** to their user ID

### Recommended: Add Role Field

```sql
-- Add role column to users table
ALTER TABLE users 
ADD COLUMN IF NOT EXISTS role TEXT DEFAULT 'user';

-- Update worker accounts
UPDATE users 
SET role = 'worker' 
WHERE id IN ('worker-id-1', 'worker-id-2');
```

---

## Storage Configuration

### Create Storage Bucket

1. Go to Supabase Dashboard → Storage
2. Create bucket named `sewamitr` (if not exists)
3. Set bucket to **Public** for image access
4. Create folders:
   - `updates/` - For worker progress photos
   - `issues/` - For original issue photos
   - `profiles/` - For profile pictures

### Storage Policies

```sql
-- Allow authenticated users to upload to updates folder
CREATE POLICY "Allow authenticated uploads to updates"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'sewamitr' AND (storage.foldername(name))[1] = 'updates');

-- Allow public read access
CREATE POLICY "Allow public read access"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'sewamitr');
```

---

## Testing Checklist

- [ ] Copy Supabase credentials to `.env`
- [ ] Run `flutter pub get`
- [ ] Create a test worker account
- [ ] Assign a test issue to the worker
- [ ] Login with worker credentials
- [ ] View assigned issues
- [ ] Open an issue to update
- [ ] Verify map shows correct location
- [ ] Upload progress photos
- [ ] Update status and progress
- [ ] Submit update
- [ ] Verify update is saved in database
- [ ] Build APK successfully

---

## Troubleshooting

### Issue: "No issues assigned"
- Check that issues have `assigned_to` set to worker's user ID
- Verify worker is logged in with correct account

### Issue: "Failed to upload image"
- Check storage bucket exists and is public
- Verify storage policies allow uploads
- Check internet connection

### Issue: "Map not loading"
- Verify internet connection
- Check that latitude/longitude are valid numbers
- Ensure OpenStreetMap tiles are accessible

### Issue: "Login failed"
- Verify Supabase credentials in `.env`
- Check worker account exists in Supabase
- Verify email and password are correct

---

## Deployment

### Distribute APK to Workers

1. Build release APK:
   ```bash
   flutter build apk --release
   ```

2. Find APK at:
   ```
   build/app/outputs/flutter-apk/app-release.apk
   ```

3. Share via:
   - Google Drive
   - Email
   - WhatsApp
   - Direct USB transfer

### Install on Android Devices

1. Enable "Install from Unknown Sources" on device
2. Transfer APK to device
3. Open APK file to install
4. Grant required permissions (Camera, Storage, Location)

---

## Next Steps

1. ✅ Copy Supabase credentials
2. ✅ Test the app locally
3. ✅ Create worker accounts
4. ✅ Assign test issues
5. ✅ Build and distribute APK
6. 📱 Deploy to field workers
7. 📊 Monitor worker progress
8. 🔄 Iterate based on feedback
