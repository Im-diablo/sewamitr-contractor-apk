-- Add priority column to issues table
ALTER TABLE public.issues 
ADD COLUMN IF NOT EXISTS priority TEXT DEFAULT 'medium' CHECK (priority IN ('low', 'medium', 'high', 'urgent'));

-- Create index for better query performance
CREATE INDEX IF NOT EXISTS idx_issues_priority ON public.issues(priority);

-- Update existing rows to have default priority
UPDATE public.issues SET priority = 'medium' WHERE priority IS NULL;
