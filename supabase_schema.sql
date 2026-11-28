-- ==============================================================================
-- FLAKITHA NAILS - ESQUEMA DE BASE DE DATOS SUPABASE (PostgreSQL + Auth RLS)
-- Copia y pega este script en el "SQL Editor" de tu panel de Supabase y dale a RUN.
-- ==============================================================================

-- 1. Tabla de Perfil y Configuración del Estudio
CREATE TABLE IF NOT EXISTS public.studio_profile (
    id TEXT PRIMARY KEY DEFAULT 'studio_flakitha_01',
    name TEXT NOT NULL DEFAULT 'Flakitha Nails',
    specialty TEXT NOT NULL DEFAULT 'Nail Artist • Manicure Ruso • Pedicure Spa • Acrílico & Gel',
    bio TEXT DEFAULT 'Espacio boutique dedicado al cuidado estético, higiene rigurosa y diseños en tendencia.',
    schedule TEXT DEFAULT 'Lunes a Sábado: 10:00 AM - 7:30 PM • Atención exclusiva con cita previa',
    avatar_url TEXT DEFAULT 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=400&q=80',
    banner_url TEXT DEFAULT 'https://images.unsplash.com/photo-1604654894610-df63bc536371?auto=format&fit=crop&w=1200&q=80',
    address TEXT DEFAULT 'Av. Paseo de las Palmas 420, Lomas de Chapultepec, CDMX',
    maps_url TEXT DEFAULT 'https://maps.google.com/?q=19.4290,-99.2078',
    latitude FLOAT8 DEFAULT 19.4290,
    longitude FLOAT8 DEFAULT -99.2078,
    categories TEXT[] DEFAULT ARRAY['Todos', 'Manicure', 'Pedicure', 'Acrílico / Gel', 'Nail Art', 'Jelish', 'Soft Gel'],
    whatsapp_number TEXT DEFAULT '5215587654321',
    default_whatsapp_message TEXT DEFAULT '¡Hola Flakitha Nails! ✨ Vi tu portafolio y me gustaría consultar disponibilidad para agendar una cita de:',
    instagram_url TEXT DEFAULT 'https://instagram.com/flakitha_nails',
    facebook_url TEXT DEFAULT 'https://facebook.com/flakithanails',
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Tabla de Trabajos del Portafolio (Fotos y Videos)
CREATE TABLE IF NOT EXISTS public.portfolio_items (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    category TEXT NOT NULL,
    media_url TEXT NOT NULL,
    thumbnail_url TEXT,
    media_type TEXT DEFAULT 'image',
    technique TEXT,
    description TEXT,
    likes INT4 DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Inserción de datos iniciales en studio_profile (si no existen)
INSERT INTO public.studio_profile (id, name, specialty, bio, schedule, address, maps_url)
VALUES (
    'studio_flakitha_01',
    'Flakitha Nails',
    'Nail Artist • Manicure Ruso • Pedicure Spa • Acrílico & Gel',
    'Espacio boutique dedicado al cuidado estético, higiene rigurosa y diseños en tendencia.',
    'Lunes a Sábado: 10:00 AM - 7:30 PM • Atención exclusiva con cita previa',
    'Av. Paseo de las Palmas 420, Lomas de Chapultepec, CDMX',
    'https://maps.google.com/?q=19.4290,-99.2078'
)
ON CONFLICT (id) DO NOTHING;

-- 4. Habilitar Row Level Security (RLS)
ALTER TABLE public.studio_profile ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.portfolio_items ENABLE ROW LEVEL SECURITY;

-- Políticas para lectura pública (Cualquier visitante/clienta puede ver el portafolio y perfil)
DROP POLICY IF EXISTS "Lectura pública de studio_profile" ON public.studio_profile;
CREATE POLICY "Lectura pública de studio_profile"
    ON public.studio_profile FOR SELECT
    USING (true);

DROP POLICY IF EXISTS "Lectura pública de portfolio_items" ON public.portfolio_items;
CREATE POLICY "Lectura pública de portfolio_items"
    ON public.portfolio_items FOR SELECT
    USING (true);

-- Políticas de escritura: Permite a usuarios autenticados vía Supabase Auth O con la clave anónima del frontend
DROP POLICY IF EXISTS "Modificación de studio_profile" ON public.studio_profile;
CREATE POLICY "Modificación de studio_profile"
    ON public.studio_profile FOR ALL
    USING (true)
    WITH CHECK (true);

DROP POLICY IF EXISTS "Gestión de portfolio_items" ON public.portfolio_items;
CREATE POLICY "Gestión de portfolio_items"
    ON public.portfolio_items FOR ALL
    USING (true)
    WITH CHECK (true);
