# SewaMitr Worker App Setup Guide

This guide will help you set up the SewaMitr Worker App.

## 📋 Prerequisites

- **Flutter SDK**: Version 3.0 or higher.
- **Supabase Project**: Must be already set up (usually shared with the Citizen App).

## 🛠️ Step 1: Database Setup

**If you have already set up the Citizen App, you can skip to Step 1.2.**

1.  **Core Database Setup**:
    - Go to your Supabase project's SQL Editor.
    - Run the contents of `db.sql` (found in the main Citizen App directory `sewamitr - main/db.sql`).

2.  **Worker Extensions**:
    - Open `database/setup.sql` in this project's directory.
    - Run the SQL content in your Supabase SQL Editor.
    - This adds the necessary columns (`role`, `assigned_to`), functions, and views for worker functionality.

3.  **Storage**:
    - Ensure a public bucket named `sewamitr` exists.

## ⚙️ Step 2: Create Worker Accounts

The Worker App requires users to have a specific role (`worker`) to log in. Normal users cannot access this app.

1.  **Create a User**:
    - Sign up a new user using the Citizen App or manually via the Supabase Dashboard -> Authentication -> **Add User**.
2.  **Assign Worker Role**:
    - Go to the **SQL Editor** in Supabase.
    - Run the following SQL command (replace with actual email):
      ```sql
      UPDATE users 
      SET role = 'worker', 
          name = 'Field Worker Name' -- Optional: set a display name
      WHERE email = 'worker@example.com';
      ```
    - *Verification*: Go to the `users` table and check that the `role` column says `worker` for that user.

## ⚙️ Step 3: Environment Configuration

1.  **Get API Keys**:
    - In Supabase, go to **Project Settings** -> **API**.
    - Find your **Project URL** and **anon public** key.

2.  **Configure App**:
    - Create a `.env` file in the project root:
      ```env
      SUPABASE_URL=https://your-project-id.supabase.co
      SUPABASE_ANON_KEY=your-long-anon-key-here
      ```

## 📱 Step 4: Run the App

1.  **Install Dependencies**:
    ```bash
    flutter pub get
    ```

2.  **Run**:
    ```bash
    flutter run
    ```

## ⚠️ Important Notes

- **Role-Based Access**: If you try to log in with a normal user account (role=`user`), the app will show an "Unauthorized" or "Access Denied" error. You **MUST** update the role to `worker` in the database.
- **Shared Data**: This app connects to the same database as the Citizen App. Issues reported there will appear here.
