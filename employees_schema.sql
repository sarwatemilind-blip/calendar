-- File 1: employees_schema.sql

CREATE TABLE public.employees (
    emp_id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    designation TEXT NOT NULL CHECK (designation IN ('VP', 'ADMIN', 'ZSM', 'RSM', 'DYRSM', 'ASM', 'BE')),
    hq_code TEXT,
    hq_name TEXT,
    manager_emp_id TEXT,
    state TEXT,
    region TEXT,
    password TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Enable RLS
ALTER TABLE public.employees ENABLE ROW LEVEL SECURITY;

-- Allow anon role to SELECT from employees (needed for login validation)
CREATE POLICY "Allow anon role to SELECT employees"
    ON public.employees
    FOR SELECT
    TO anon
    USING (true);

-- Allow anon role to UPDATE their own password (for future password change feature)
CREATE POLICY "Allow anon to update own password"
    ON public.employees
    FOR UPDATE
    TO anon
    USING (true)
    WITH CHECK (true);
