-- SewaMitr Worker App Database Setup
-- Run this script in your Supabase SQL Editor

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create users table (extends Supabase auth.users)
CREATE TABLE IF NOT EXISTS public.users (
    id UUID REFERENCES auth.users(id) PRIMARY KEY,
    email TEXT UNIQUE NOT NULL,
    full_name TEXT NOT NULL,
    phone TEXT,
    role TEXT DEFAULT 'worker' CHECK (role IN ('worker', 'admin', 'supervisor')),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create categories table
CREATE TABLE IF NOT EXISTS public.categories (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL,
    name_hi TEXT, -- Hindi translation
    description TEXT,
    icon TEXT,
    color TEXT DEFAULT '#2196F3',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create issues table
CREATE TABLE IF NOT EXISTS public.issues (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    category_id UUID REFERENCES public.categories(id),
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed', 'cancelled')),
    priority TEXT DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    progress INTEGER DEFAULT 0 CHECK (progress >= 0 AND progress <= 100),
    
    -- Location details
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    address TEXT,
    ward_number TEXT,
    
    -- Assignment
    assigned_to UUID REFERENCES public.users(id),
    assigned_at TIMESTAMP WITH TIME ZONE,
    
    -- Images
    before_images TEXT[], -- Array of image URLs
    after_images TEXT[], -- Array of image URLs
    
    -- Update logs
    update_logs JSONB DEFAULT '[]'::jsonb,
    
    -- Timestamps
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    completed_at TIMESTAMP WITH TIME ZONE,
    
    -- Reporter info
    reporter_name TEXT,
    reporter_phone TEXT,
    reporter_email TEXT
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_issues_assigned_to ON public.issues(assigned_to);
CREATE INDEX IF NOT EXISTS idx_issues_status ON public.issues(status);
CREATE INDEX IF NOT EXISTS idx_issues_category ON public.issues(category_id);
CREATE INDEX IF NOT EXISTS idx_issues_created_at ON public.issues(created_at);

-- Enable Row Level Security
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.issues ENABLE ROW LEVEL SECURITY;

-- RLS Policies

-- Users can read their own data
CREATE POLICY "Users can read own data" ON public.users
    FOR SELECT USING (auth.uid() = id);

-- Users can update their own data
CREATE POLICY "Users can update own data" ON public.users
    FOR UPDATE USING (auth.uid() = id);

-- Everyone can read categories
CREATE POLICY "Anyone can read categories" ON public.categories
    FOR SELECT USING (true);

-- Workers can read issues assigned to them
CREATE POLICY "Workers can read assigned issues" ON public.issues
    FOR SELECT USING (assigned_to = auth.uid());

-- Workers can update issues assigned to them
CREATE POLICY "Workers can update assigned issues" ON public.issues
    FOR UPDATE USING (assigned_to = auth.uid());

-- Insert sample categories
INSERT INTO public.categories (name, name_hi, description, icon, color) VALUES
('Road Maintenance', 'सड़क रखरखाव', 'Potholes, road repairs, street lighting', 'road', '#FF5722'),
('Water Supply', 'जल आपूर्ति', 'Water leakage, supply issues, quality problems', 'water_drop', '#2196F3'),
('Waste Management', 'अपशिष्ट प्रबंधन', 'Garbage collection, cleanliness, disposal', 'delete', '#4CAF50'),
('Electricity', 'बिजली', 'Power outages, street lights, electrical issues', 'electrical_services', '#FFC107'),
('Drainage', 'जल निकासी', 'Blocked drains, sewage, waterlogging', 'water', '#607D8B'),
('Public Safety', 'सार्वजनिक सुरक्षा', 'Security, traffic, emergency services', 'security', '#E91E63'),
('Parks & Recreation', 'पार्क और मनोरंजन', 'Park maintenance, playgrounds, public spaces', 'park', '#8BC34A'),
('Health & Sanitation', 'स्वास्थ्य और स्वच्छता', 'Public health, sanitation, hygiene', 'health_and_safety', '#009688')
ON CONFLICT DO NOTHING;

-- Insert test worker users (these will need to be created in Supabase Auth first)
-- You can create these users through Supabase Dashboard or Auth API

-- Insert sample issues for testing
INSERT INTO public.issues (
    title, description, category_id, status, priority, progress,
    latitude, longitude, address, ward_number,
    reporter_name, reporter_phone, reporter_email,
    update_logs
) VALUES
(
    'Pothole on Main Street',
    'Large pothole causing traffic issues near the market area. Needs immediate attention.',
    (SELECT id FROM public.categories WHERE name = 'Road Maintenance' LIMIT 1),
    'pending',
    'high',
    0,
    28.6139, 77.2090,
    'Main Street, Near Central Market',
    'Ward 15',
    'Rajesh Kumar',
    '+91-9876543210',
    'rajesh@example.com',
    '[]'::jsonb
),
(
    'Water Leakage in Residential Area',
    'Continuous water leakage from main pipeline affecting multiple households.',
    (SELECT id FROM public.categories WHERE name = 'Water Supply' LIMIT 1),
    'in_progress',
    'medium',
    25,
    28.6129, 77.2295,
    'Sector 12, Block A',
    'Ward 8',
    'Priya Sharma',
    '+91-9876543211',
    'priya@example.com',
    '[{"timestamp": "2024-01-15T10:30:00Z", "progress": 25, "status": "in_progress", "notes": "Started repair work, materials arranged"}]'::jsonb
),
(
    'Garbage Not Collected',
    'Garbage has not been collected for 3 days in residential colony.',
    (SELECT id FROM public.categories WHERE name = 'Waste Management' LIMIT 1),
    'pending',
    'medium',
    0,
    28.6149, 77.2085,
    'Green Valley Colony, Sector 5',
    'Ward 22',
    'Amit Singh',
    '+91-9876543212',
    'amit@example.com',
    '[]'::jsonb
),
(
    'Street Light Not Working',
    'Multiple street lights not working on the main road causing safety issues.',
    (SELECT id FROM public.categories WHERE name = 'Electricity' LIMIT 1),
    'completed',
    'high',
    100,
    28.6159, 77.2195,
    'MG Road, Near Bus Stand',
    'Ward 5',
    'Sunita Devi',
    '+91-9876543213',
    'sunita@example.com',
    '[{"timestamp": "2024-01-10T09:00:00Z", "progress": 50, "status": "in_progress", "notes": "Identified faulty transformer"}, {"timestamp": "2024-01-12T16:30:00Z", "progress": 100, "status": "completed", "notes": "All street lights restored"}]'::jsonb
),
(
    'Blocked Drainage System',
    'Drainage system blocked causing waterlogging during rain.',
    (SELECT id FROM public.categories WHERE name = 'Drainage' LIMIT 1),
    'in_progress',
    'urgent',
    60,
    28.6169, 77.2105,
    'Old City Area, Lane 3',
    'Ward 18',
    'Mohammad Ali',
    '+91-9876543214',
    'ali@example.com',
    '[{"timestamp": "2024-01-14T11:00:00Z", "progress": 30, "status": "in_progress", "notes": "Started cleaning work"}, {"timestamp": "2024-01-16T14:00:00Z", "progress": 60, "status": "in_progress", "notes": "Major blockage cleared, final cleaning pending"}]'::jsonb
);

-- Function to update the updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON public.users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_issues_updated_at BEFORE UPDATE ON public.issues
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Function to add update log entry when issue is updated
CREATE OR REPLACE FUNCTION add_issue_update_log()
RETURNS TRIGGER AS $$
BEGIN
    -- Only add log if progress or status changed
    IF OLD.progress != NEW.progress OR OLD.status != NEW.status THEN
        NEW.update_logs = NEW.update_logs || jsonb_build_object(
            'timestamp', NOW(),
            'progress', NEW.progress,
            'status', NEW.status,
            'notes', COALESCE(NEW.description, ''),
            'updated_by', auth.uid()
        );
        
        -- Set completed_at when status becomes completed
        IF NEW.status = 'completed' AND OLD.status != 'completed' THEN
            NEW.completed_at = NOW();
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create trigger for update logs
CREATE TRIGGER add_issue_update_log_trigger BEFORE UPDATE ON public.issues
    FOR EACH ROW EXECUTE FUNCTION add_issue_update_log();

-- Grant necessary permissions
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;

-- Success message
DO $$
BEGIN
    RAISE NOTICE 'SewaMitr Worker App database setup completed successfully!';
    RAISE NOTICE 'Sample data inserted: % categories, % issues', 
        (SELECT COUNT(*) FROM public.categories),
        (SELECT COUNT(*) FROM public.issues);
END $$;