# Supabase Setup Guide

## 📋 Prerequisites

Make sure you have:
- A Supabase account (https://supabase.com)
- Your Supabase project created

## 🔧 Setup Steps

### 1. Get Your Supabase Credentials

1. Go to your [Supabase Dashboard](https://supabase.com/dashboard)
2. Select your project
3. Navigate to **Settings** → **API**
4. Copy the following values:
   - **Project URL** (e.g., `https://fksgqkjunbixekhiixix.supabase.co`)
   - **anon public** key (starts with `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...`)

### 2. Configure Environment Variables

1. Open the `.env` file in your project root
2. Replace the placeholder values:

```env
SUPABASE_URL=https://your-project-url.supabase.co
SUPABASE_ANON_KEY=your_actual_anon_key_here
```

### 3. Database Setup

Make sure your Supabase database has the required tables:

#### Users Table
```sql
CREATE TABLE users (
  id UUID REFERENCES auth.users ON DELETE CASCADE,
  email TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  last_name TEXT,
  phone TEXT,
  bio TEXT,
  birth_date DATE,
  gender TEXT,
  photo_url TEXT,
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'suspended')),
  role TEXT DEFAULT 'user' CHECK (role IN ('admin', 'moderator', 'user')),
  email_verified BOOLEAN DEFAULT FALSE,
  phone_verified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  deleted_at TIMESTAMP WITH TIME ZONE
);
```

#### Messages Table
```sql
CREATE TABLE messages (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  sender_id UUID REFERENCES users(id) ON DELETE CASCADE,
  receiver_id UUID REFERENCES users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  message_type TEXT DEFAULT 'text' CHECK (message_type IN ('text', 'image', 'file')),
  attachment_url TEXT,
  attachment_name TEXT,
  attachment_size INTEGER,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  deleted_at TIMESTAMP WITH TIME ZONE
);
```

### 4. Run the Application

```bash
flutter pub get
flutter run
```

## 🔒 Security Notes

- Never commit your `.env` file to version control
- The `.env.example` file is safe to commit as it contains no real credentials
- Use the **anon public** key, not the service_role key for client-side applications

## 🐛 Troubleshooting

### Common Issues:

1. **"Invalid API key" error**: Make sure you're using the correct anon key from Supabase dashboard
2. **"No host specified" error**: Check that your SUPABASE_URL is correct and starts with `https://`
3. **Database connection errors**: Verify your database tables exist and RLS policies are configured

### Verify Connection:

The app will automatically verify the database connection on startup. Check the console for:
- ✅ Success messages
- ❌ Error messages with details
